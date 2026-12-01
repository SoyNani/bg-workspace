# MH-001: Malla horaria: crear un tipo de horario de diciembre sin día de descanso y marcar a los empleados con horas pendientes por compensar

> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-30 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/MH-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.
> Mockup aprobado: [`docs/mockups/MH-001-horario-diciembre.html`](../../mockups/MH-001-horario-diciembre.html).

## 1. Resumen

En diciembre, los jefes necesitan programar semanas de 7 días con más horas de las que hoy permite la malla horaria. Hoy un tipo de horario exige al menos un día de descanso y se rechaza si pasa del tope semanal, que es la jornada más las horas extras (`api/malla-horaria/parametros`; con jornada 42 y extras 12, el tope es 54 h). Además, la empresa no tiene cómo saber después qué empleados trabajaron horas de más en diciembre que deben compensarse en enero o liquidarse.

La solución es un tipo de horario con la casilla «Horario de diciembre». Este tipo no tiene días de descanso y su tope es jornada + extras + 8 h. Las horas que pasan del tope normal no se muestran como extras, sino como pendientes por compensar, con un chip propio. Cuando el Jefe Inmediato aprueba una malla con ese tipo, el empleado queda marcado «Pendiente por compensatorio» en un registro que se puede consultar. Se reutiliza el flujo actual de tipos, asignación y aprobación en lugar de crear uno paralelo. El informe y el cierre del compensatorio quedan para después (D10, D13).

## 2. Resultado esperado

- [ ] Al crear un tipo de horario entre el 1 de noviembre y el 3 de enero, el Jefe Inmediato ve, debajo de la fila «Especial · Festivos», la tarjeta «Horario de diciembre» y puede marcarla; fuera de esas fechas la tarjeta no aparece (D23, D24). Al marcarla, se apagan «Horario especial» y «Horario con festivos», los 7 días quedan laborales y no se puede marcar descanso.
- [ ] Un tipo de diciembre acepta entre la jornada y jornada + extras + 8 horas semanales (con 42/12: de 42 a 62 h) y siempre va al flujo de aprobación.
- [ ] Las horas que pasan de jornada + extras se muestran en el chip «Diciembre · N h pendientes» y no como extras. El chip va cerrado por defecto, se despliega con la explicación al tocarlo y es de color cian.
- [ ] El chip aparece en la creación del tipo, en la aprobación y consulta de tipos (Jefe Superior y Jefe de Área) y en cada empleado de la malla que aprueba el Jefe Inmediato.
- [ ] Un tipo de diciembre solo se asigna en semanas de domingo a sábado con al menos un día en diciembre. En una semana sin días de diciembre, los tipos de diciembre aparecen deshabilitados en la lista de tipos con la nota «Solo para semanas con días de diciembre» (D22).
- [ ] Antes de aprobar la malla, el Jefe Inmediato ve una confirmación que dice que los empleados con tipo de diciembre quedan «Pendiente por compensatorio».
- [ ] Cuando la malla aprobada baja al CRM, cada empleado con tipo de diciembre queda registrado como «Pendiente por compensatorio», con su asignación, tipo, semana, horas pendientes y fecha de aprobación.

## 3. Criterios de aceptación

Parámetros de ejemplo: HorasJornadaSemana 42 y HorasExtraSemana 12.

1. Dado un tipo nuevo con «Horario de diciembre» marcado, cuando el Jefe Inmediato programa 7 días, entonces ningún día puede quedar como descanso y «Horario especial» y «Horario con festivos» quedan apagados.
2. Dado un tipo de diciembre de 60 h, cuando se guarda, entonces queda pendiente de aprobación y muestra 12 h extras y «Diciembre · 6 h pendientes».
3. Dado un tipo de diciembre de 63 h, cuando se intenta guardar, entonces se rechaza por pasar el tope de 62 h. Con 41 h, se rechaza por no llegar a la jornada.
4. Dado un tipo de diciembre de 50 h, cuando se guarda, entonces va a aprobación con 8 h extras y «Diciembre · 0 h pendientes».
5. Dado un tipo sin la casilla, cuando se programan 60 h, entonces se rechaza como hoy (tope 54 h).
6. Dado un tipo de diciembre, cuando el Jefe Superior o el Jefe de Área lo ven en Aprobaciones o en Consultar tipos, entonces ven el chip cerrado y, al tocarlo, la explicación de las horas pendientes.
7. Dada la asignación con la semana 29 nov–5 dic, 20–26 dic o 27 dic–2 ene de 2026 elegida, cuando se abre la lista de tipos, entonces los tipos de diciembre se pueden elegir. Con 22–28 nov o 3–9 ene de 2027, aparecen deshabilitados con la nota y los tipos normales siguen disponibles (D22).
8. Dada una malla con dos empleados, uno con tipo de diciembre de 60 h y otro con tipo normal, cuando el Jefe Inmediato toca «Aprobar», entonces la confirmación nombra al primero. Al aceptar y bajar al CRM, solo el primero queda «Pendiente por compensatorio» con 6 h.
9. Dada una malla con tipo de diciembre que falla al bajar al CRM, cuando el Jefe Inmediato la aprueba, entonces no queda ninguna marca.
10. Dado un tipo de diciembre de 50 h aprobado en una malla, cuando baja al CRM, entonces el empleado queda marcado con 0 h pendientes (D14).
11. Dado el 4 de enero de 2027, cuando el Jefe Inmediato abre la creación de un tipo, entonces solo ve «Especial» y «Festivos». El 1 de noviembre y el 3 de enero sí ve la tarjeta «Horario de diciembre» (D24).

## 4. Alcance

**Incluido:** casilla y reglas del tipo de diciembre en creación y validación (front y back), chip en las tres pantallas, validación de semanas en asignación (front y back), confirmación previa a aprobar la malla y registro de la marca al bajar al CRM.

**Excluido:** informe de pendientes (otra funcionalidad, D13); programar o cerrar el compensatorio en enero y la liquidación (más adelante, D10); célula `legacy` (no tiene malla horaria); corregir el cálculo de extras de los tipos normales (deuda aparte).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | El ID es MH-001. | Carpeta y rama `feature/MH-001`. |
| D2 | Tamaño arquitectónico. | Front y back, con DDL. |
| D3 | Nace de `dev`; `/implementar` crea `feature/MH-001` desde `origin/dev` en los dos repos. | Hoy no se crea ninguna rama. |
| D4 | Tope = HorasJornadaSemana + HorasExtraSemana + 8, con valores de `parametros`. Las 8 horas no se muestran como extras. | El tope se calcula con los parámetros, no con un valor fijo. |
| D5 | El tipo de diciembre siempre tiene 0 días de descanso. | La generación de descansos al aprobar la malla no crea descanso para este tipo. |
| D6 | La asignación puede extenderse a la semana que cruza a enero. | La precisa D16. |
| D7 | Pendientes = horas por encima de jornada + extras, hasta 8. Todo empleado con el tipo aprobado queda marcado. | Extras mostradas = mín(extras, programadas − jornada); pendientes = máx(0, programadas − jornada − extras). |
| D8 | Revisada por D16. | — |
| D9 | La marca se crea al aprobar la malla y bajarla al CRM; si se rechaza, no hay marca. | La marca se escribe en la misma operación de `aprobar-mallaV2`, después de que el CRM responde bien. |
| D10 | Fuera de alcance: compensatorio de enero y liquidación. | La marca no tiene estados de cierre en este REQ. |
| D11 | La marca nace con la aprobación del Jefe Inmediato; JS y JA aprueban el tipo como hoy. | Sin roles nuevos. |
| D12 | Casilla propia «Horario de diciembre», separada de Horario especial. | Nueva bandera en el tipo de horario. |
| D13 | El informe queda fuera; la marca queda consultable con empleado, asignación, tipo, desde, hasta, horas pendientes y fecha de aprobación. | Tabla de marcas con esas columnas. |
| D14 | Cualquier total hasta el tope; se marca aunque las horas pendientes sean 0. | Se marca aunque pendientes = 0. |
| D15 | Chip en aprobación de tipo y malla del JI. | Ver D20. |
| D16 | Una semana dom–sáb es válida si al menos un día cae en diciembre. | Validación en el selector y en el back al agregar la asignación. |
| D17 | «Horario de diciembre» excluye «Horario especial» y «Horario con festivos». | El back rechaza la combinación. |
| D18 | Mínimo = jornada. | Rango de jornada a jornada + extras + 8. |
| D19 | Aviso de semana inválida en el selector; confirmación previa a aprobar la malla. | Dos componentes de UI nuevos. |
| D20 | Chip cerrado por defecto, desplegable, color cyan400 `#00B7D4`. | Componente de chip reutilizado en las tres pantallas. |
| D21 | Mockup aprobado. | Fuente de verdad visual. |
| D22 | El aviso de semana inválida va en la lista de tipos (tipos de diciembre deshabilitados con nota), no en el selector de semanas, que queda como hoy. Revisa la parte del selector de D19 y la pestaña 3 del mockup. | El selector no recibe el tipo; la lista de tipos sí conoce la semana. |
| D23 | Especial y Festivos en una fila; Horario de diciembre en tarjeta propia debajo. Revisa la forma de D12 y la pestaña 1 del mockup. | Tres switches en columna ocupan demasiado. |
| D24 | La tarjeta de diciembre solo aparece del 1 de noviembre al 3 de enero. Los tipos ya creados siguen como hoy. Revisa la parte de D8 de «cualquier fecha». | En enero el tipo queda desactivado. |
| D25 | Rediseño del modal de creación: Información, Tipo, resumen de horas y Semana (días en lista desplegable); el resumen se queda pegado arriba al hacer scroll. Revisa la pestaña 1 de D21. | La información estaba muy junta y el total debe verse mientras se configura. |

## 6. Contratos

La estructura real de las tablas y de los procedimientos `APP_MallaHoraria_*` no está en el repo: el plan la lee de la base antes de escribir el DDL.

| Qué | Repo | Cambio |
|---|---|---|
| Tabla de tipos de horario | `ConnectionAPI` (BD `pruebasbd`) | Modificado: columna bandera «es horario de diciembre» (bit, por defecto 0). |
| Tabla nueva de pendientes por compensatorio | `ConnectionAPI` (BD `pruebasbd`) | Nueva: empleado, asignación, tipo, fecha desde, fecha hasta, horas pendientes, fecha de aprobación, usuario que aprobó. Una fila por empleado y asignación aprobada. |
| `POST api/malla-horaria/tipos-horario` (creación) y su procedimiento | `ConnectionAPI` | Modificado: recibe la bandera; valida 0 descansos, sin especial ni festivo, y horas entre jornada y jornada + extras + 8. Siempre deja el tipo pendiente de aprobación. |
| Consulta de tipos (aprobación y consulta) | `ConnectionAPI` | Modificado: devuelve la bandera y las horas pendientes; las extras no incluyen las pendientes. |
| `asignacionesV2` (agregar) | `ConnectionAPI` | Modificado: con tipo de diciembre, rechaza semanas sin ningún día en diciembre. |
| `POST api/malla-horaria/aprobar-mallaV2` | `ConnectionAPI` | Modificado: tras bajar bien al CRM, registra la marca de cada empleado con tipo de diciembre; no genera descansos para ese tipo. |
| Pantallas de creación, aprobación, asignación y aprobación de malla | `MobileBaguer` | Modificado según el mockup: casilla, chip, aviso en el selector y confirmación. |

## 7. Despliegue

**Linaje:** `feature/MH-001` nace de `dev` en `ConnectionAPI` y `MobileBaguer`, porque no hay REQ de malla sin desplegar en `origin/dev` (D3). Tren: —.
**SQL / DDL:** 1) columna nueva en la tabla de tipos; 2) tabla de pendientes por compensatorio; 3) procedimientos de creación, consulta de tipos, asignación y aprobación modificados. El DDL va en `migracion.sql` y lo aplica quien despliega.
**Pre-requisitos operativos:** OPS-MH-001-1: aplicar `migracion.sql` en la base antes de publicar el API. Debe estar en producción antes del 1 de diciembre de 2026 para que la semana del 29 nov–5 dic sea asignable.
**Orden de deploy entre repos:** SQL → `ConnectionAPI` → `MobileBaguer`.

## 8. Dependencias y deuda

- **Depende de:** acceso de lectura a la base para leer la definición real de las tablas y los procedimientos de malla (no hay `.sql` en el repo).
- **Toca lo mismo que:** las ramas locales `fix-malla` y `merge-contActivacion-malla` de `MobileBaguer`, que no están en `origin/dev`. Si se van a subir, deben entrar a `dev` antes de que `/implementar` cree la rama.
- **Deuda documentada:** el cálculo de horas extras de los procedimientos está marcado en la app como «puede ser incorrecto» y tiene una nota de bug en el módulo; este REQ no lo corrige. La marca no tiene cierre (compensado o liquidado) hasta el REQ de compensatorio.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-30 |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
