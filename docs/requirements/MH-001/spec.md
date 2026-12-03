# MH-001: Malla horaria: crear un tipo de horario de temporada sin día de descanso y mostrar las horas por compensar aparte de las extras

> **Repos:** `flutter/MobileBaguer` (el back lo hace otro equipo, D26) · **Autor:** Laura Lopez · **Fecha:** 2026-11-30 · **Revisada:** 2026-12-03 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/MH-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.
> Mockup aprobado: [`docs/mockups/MH-001-horario-diciembre.html`](../../mockups/MH-001-horario-diciembre.html) (pestaña 1: diseño «Nuevo», D25). Los textos «diciembre» del mockup se leen como «temporada» (D27).

## 1. Resumen

En diciembre, los jefes necesitan programar semanas de 7 días con más horas de las que hoy permite la malla horaria. Hoy un tipo de horario exige al menos un día de descanso y se rechaza si pasa del tope semanal, que es la jornada más las horas extras (`api/malla-horaria/parametros`; con jornada 42 y extras 12, el tope es 54 h). Además, la empresa no tiene cómo saber después qué empleados trabajaron horas de más que deben compensarse en enero o liquidarse.

La solución es un tipo de horario con la opción «Horario de temporada». Este tipo no tiene días de descanso y su tope es jornada + extras + las horas adicionales de temporada, que junto con las fechas de la temporada vienen de los parámetros del API. Las horas que pasan del tope normal no se muestran como extras, sino como horas por compensar, con un chip propio. El back (otro equipo, D26) guarda la bandera, devuelve las horas por compensar en los tipos y las asignaciones, y rechaza asignar el tipo fuera de las fechas; de ahí saldrá el informe. Este REQ es la parte de la app. El informe y el cierre del compensatorio quedan para después (D10, D13).

## 2. Resultado esperado

- [ ] Al crear un tipo de horario, el modal tiene el diseño «Nuevo» del mockup: Información, Tipo, resumen de horas (que se queda pegado arriba al hacer scroll) y Semana con los días en lista desplegable, cada uno con «Copiar el {día} a los demás días» (D25).
- [ ] Entre el domingo de la semana que contiene la fecha «desde» de la temporada y la fecha «hasta», el Jefe Inmediato ve, debajo de «Especial · Festivos», la tarjeta «Horario de temporada» y puede marcarla; fuera de esas fechas, o si el API no trae parámetros de temporada, la tarjeta no aparece (D29). Al marcarla, se apagan «Especial» y «Festivos», los 7 días quedan laborales y no se puede marcar descanso.
- [ ] Un tipo de temporada acepta entre la jornada y jornada + extras + horas adicionales (con 42/12/8: de 42 a 62 h), siempre va al flujo de aprobación y se envía con `esTemporada: true`, también al validar duplicados (D33).
- [ ] Las horas que pasan de jornada + extras se muestran en el chip «Temporada · N h por compensar» y no como extras. El chip va cerrado por defecto, se despliega con la explicación al tocarlo y es de color cian.
- [ ] El chip aparece en la creación del tipo, en la aprobación y consulta de tipos (Jefe Superior y Jefe de Área) y en cada empleado de la malla que aprueba el Jefe Inmediato, con las horas por compensar que devuelve el API.
- [ ] Cuando el API rechaza una asignación, la app muestra el motivo que devuelve (D31).
- [ ] Antes de aprobar la malla, el Jefe Inmediato ve un aviso que nombra a los empleados con horario de temporada y sus horas por compensar (D32).

## 3. Criterios de aceptación

Parámetros de ejemplo: HorasJornadaSemana 42, HorasExtraSemana 12 y temporada del 1 de diciembre de 2026 al 3 de enero de 2027 con 8 horas adicionales.

1. Dado un tipo nuevo con «Horario de temporada» marcado, cuando el Jefe Inmediato programa 7 días, entonces ningún día puede quedar como descanso y «Especial» y «Festivos» quedan apagados.
2. Dado un tipo de temporada de 60 h, cuando se guarda, entonces el request lleva `esTemporada: true`, queda pendiente de aprobación y muestra 12 h extras y «Temporada · 6 h por compensar».
3. Dado un tipo de temporada de 63 h, cuando se intenta guardar, entonces la app lo rechaza por pasar el tope de 62 h. Con 41 h, lo rechaza por no llegar a la jornada.
4. Dado un tipo de temporada de 50 h, cuando se guarda, entonces va a aprobación con 8 h extras y «Temporada · 0 h por compensar».
5. Dado un tipo sin la opción, cuando se programan 60 h, entonces se rechaza como hoy (tope 54 h) y el tipo no se crea.
6. Dado un tipo de temporada, cuando el Jefe Superior o el Jefe de Área lo ven en Aprobaciones o en Consultar tipos, entonces ven el chip cerrado con las `horasCompensar` del API y, al tocarlo, la explicación.
7. Dada una asignación de un tipo de temporada en la semana 3–9 de enero de 2027, cuando el API la rechaza, entonces la app muestra el mensaje del API y la asignación no queda guardada.
8. Dada una malla con dos empleados, uno con tipo de temporada de 60 h y otro con tipo normal, cuando el Jefe Inmediato toca «Aprobar Malla», entonces el aviso nombra solo al primero con 6 h por compensar.
9. Dado el 28 de noviembre o el 4 de enero, cuando el Jefe Inmediato abre la creación de un tipo, entonces solo ve «Especial» y «Festivos». El 29 de noviembre y el 3 de enero sí ve la tarjeta «Horario de temporada» (D29).
10. Dado que `parametros?incluirTemporada=true` no trae datos de temporada, cuando el Jefe Inmediato abre la creación, entonces la tarjeta no aparece y los tipos normales funcionan como hoy.
11. Dado un tipo de temporada con los mismos días que uno existente, cuando se toca «Crear tipo», entonces `validar-duplicado` recibe `esTemporada: true` y, si responde un id mayor que 0, la app avisa y no lo crea (D33).

## 4. Alcance

**Incluido (app):** rediseño del modal de creación (D25), opción y reglas del tipo de temporada con parámetros del API, envío de `esTemporada` al crear y al validar duplicados, chip en las tres pantallas con `horasCompensar` del API, motivo del rechazo de asignaciones y aviso antes de aprobar la malla.

**Excluido:** todo el back y el SQL (otro equipo, D26); informe de horas por compensar (otra funcionalidad, D13); programar o cerrar el compensatorio en enero y la liquidación (más adelante, D10); célula `legacy` (no tiene malla horaria); corregir el cálculo de extras de los tipos normales (deuda aparte).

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
| D34 | Hoja sin subtítulo de jornada y extras, títulos de sección en blanco, botón «Crear tipo» sin horas. Precisa D25. | El total ya se ve en el resumen pegado. |
| D26 | El back y el SQL los hace otro equipo; MH-001 queda solo en `MobileBaguer`. Revisa D2, D3, D9 y D13. | Sin `migracion.sql`, sin cambios en `ConnectionAPI`. La app usa el contrato de §6. |
| D27 | Nombre en la app: «Horario de temporada», chip «Temporada · N h por compensar», bandera `esTemporada`. | Renombrar la bandera y los textos de «diciembre». |
| D28 | Fechas y horas adicionales salen de `parametros?incluirTemporada=true`. Revisa el «+ 8» fijo de D4 y D7. | Sin constante 8: tope y horas por compensar con las horas adicionales del API. |
| D29 | La tarjeta aparece desde el domingo de la semana de «desde» hasta «hasta». Revisa D24. | Ventana calculada con los parámetros y la fecha del dispositivo. |
| D30 | Las reglas del tipo de temporada (0 descansos, tope, exclusión) solo las valida la app. | Las validaciones quedan en la app; el back no las repite. |
| D31 | Asignación: la app no repite la regla de fechas y muestra el motivo del rechazo del API. Revisa D16 y D22. | Se quita el deshabilitado por semana de la lista de tipos. |
| D32 | La confirmación previa a «Aprobar Malla» se queda como aviso, sin prometer una marca. Revisa D9, D11, D14 y D19. | Texto del aviso con nombres y horas por compensar. |
| D33 | La app llama `validar-duplicado` con `esTemporada` al crear un tipo. | Llamada nueva en la app; POR CONFIRMAR si ya existe en otra rama. |

## 6. Contratos

Lo implementa el equipo de back (D26). Los nombres exactos de los campos de temporada en `parametros` y la forma del mensaje de rechazo de `asignacionesV2` están POR CONFIRMAR con ese equipo; la app los lee tolerando que falten.

| Qué | Cambio |
|---|---|
| `POST api/malla-horaria/tipos-horario` | Nuevo atributo opcional `esTemporada` (bool). Sin él, el tipo se crea normal. |
| `POST api/malla-horaria/tipos-horario/validar-duplicado` | Recibe `esTemporada` además de bodega y días. Responde el id del tipo duplicado o 0. |
| `POST` y `PUT api/malla-horaria/asignacionesV2` | Rechaza un tipo de temporada en semanas fuera de las fechas configuradas, con un mensaje que la app muestra. |
| `GET api/malla-horaria/bodegas/{bodega}/tipos-horario` y `GET api/malla-horaria/bodegas/{bodega}/asignaciones` | Cada elemento trae `esTemporada` y `horasCompensar`. |
| `POST api/malla-horaria/tipos-horario/{idTipo}/notificar-jefes` | Con tipo de temporada, el back usa un texto propio (horas programadas, por compensar y extras). La app no cambia su llamada. |
| `GET api/malla-horaria/parametros?incluirTemporada=true` | Además de lo de siempre, trae desde, hasta y horas adicionales de temporada. Sin `incluirTemporada`, responde igual que hoy. |

## 7. Despliegue

**Linaje:** `feature/MH-001` nace de `dev` en `MobileBaguer` (D3). Tren: —.
**SQL / DDL:** ninguno en este REQ (lo lleva el equipo de back).
**Pre-requisitos operativos:** OPS-MH-001-2: el back con el contrato de §6 publicado en desarrollo antes de verificar la app contra `connectionapi-dev`, y en producción antes de publicar la app.
**Orden de deploy entre repos:** back (otro equipo) → `MobileBaguer`. La app publicada hoy sigue funcionando con el back nuevo, porque los cambios del API son opcionales.

## 8. Dependencias y deuda

- **Depende de:** el back de temporada (otro equipo) y la confirmación de los nombres de campos de `parametros` y del mensaje de rechazo de `asignacionesV2`.
- **Toca lo mismo que:** las ramas locales `fix-malla` y `merge-contActivacion-malla` de `MobileBaguer`, que no están en `origin/dev`. Una posible rama de la app que ya llame `validar-duplicado` (D33).
- **Deuda documentada:** el cálculo de horas extras de los procedimientos está marcado en la app como «puede ser incorrecto»; este REQ no lo corrige. Las horas por compensar no tienen cierre (compensado o liquidado) hasta el REQ de compensatorio.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-30; revisada 2026-12-03 (D26–D33) |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
