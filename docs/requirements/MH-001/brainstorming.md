# MH-001 · Brainstorming — Malla horaria: tipo de horario de diciembre sin día de descanso con horas pendientes por compensar

> **Fecha:** 2026-11-30 · **Tamaño:** arquitectónico · **Nace de:** `dev` (D3)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> Crear un tipo de horario especial habilitado únicamente en diciembre el cuál se podrá crear sin día de descanso y se le sumarán 8 horas al limite semanal que ya esta definido. La asignación del tipo a un empleado le debe dejar una marcación al empleado para ubicarlo como 'Pendiente por compensatorio', o algo parecido, la idea es poder identificarlo posteriormente y por medio de un informe consultar quiénes son. El tipo baja a flujo de aprobación pero no muestra las 8 horas adicionales como horas extras sino como pendientes por compensar. Y ese compensatorio se hace en el mes de enero o se liquida si aplica. crea la rama con origin dev

Fuente: arquitecta, `/iniciar` del 2026-11-30. Rama pedida: `feature/malla-horaria` desde `origin/dev`; ID asignado MH-001 (D1).

## 2. Terreno verificado

Subagente, 2026-11-30, solo lectura y `git fetch`:

- La malla horaria solo existe en la célula `flutter`; `legacy` no la tiene. Back: `ConnectionAPI` `MallaHorariaController` (`api/malla-horaria`) sobre procedimientos `APP_MallaHoraria_*` (TipoHorario_CrearNew, Asignacion_Agregar, Asignacion_AprobarMalla, Descanso, GetParametros y otros). Front: `MobileBaguer` `lib/presentation/modules/rh/malla_horaria/` (creación de tipo, asignación, flujo de aprobación, resumen histórico).
- Linaje: los dos repos en `dev`, al día con `origin/dev`. No existe `origin/feature/malla-horaria`. En `MobileBaguer` hay ramas locales `fix-malla` y `merge-contActivacion-malla` que no están en `origin/dev`.
- Catálogo de tipos de horario: ya tiene `EsHorarioEspecial`, `Motivo`, `Vigencia`, `EsFestivo`, horas programadas, extras y recargo nocturno, y aprobación por Jefe Superior y Jefe de Área. Los días del tipo guardan apertura, cierre y almuerzo. La asignación guarda el tipo, el empleado, desde, hasta, bodega y estado.
- Límite semanal: parámetros globales (`APP_MallaHoraria_GetParametros`): HorasJornadaSemana 44, HorasExtraSemana 12. Tope = 56.
- Reglas en el front: 44 h no requiere aprobación; más de 44 y hasta 56 va a aprobación; menos de 44 o más de 56 se rechaza. Máximo 1 día de descanso (2 si es festivo). Los descansos los genera el back al aprobar la malla (`APP_MallaHoraria_Descanso`).
- Las horas extras y el recargo vienen calculados por los procedimientos; el front los marca «puede ser incorrecto» (`BACKEND_HORASEXTRAS_BUG.md`).
- No existe «compensatorio» en ningún repo ni una marca de empleado parecida. Las horas extras de Gestión de empleados son un módulo aparte.
- Sin `.sql` en el repo: estructura de tablas y cálculo interno de los procedimientos POR CONFIRMAR (requiere acceso a la base).

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | El ID del REQ es MH-001 (prefijo nuevo MH, malla horaria). | La arquitecta dio un nombre de rama, no un ID. | 2026-11-30 |
| D2 | El tamaño es arquitectónico: entrevista completa. | Es una capacidad nueva con marca en el empleado, informe y compensatorio, y toca el back y el front. | 2026-11-30 |
| D3 | Nace de `dev`. `/implementar` crea `feature/MH-001` desde `origin/dev` en `flutter/ConnectionAPI` y `flutter/MobileBaguer`; hoy no se crea ninguna rama. | Es la convención del método y reemplaza la rama `feature/malla-horaria` de la idea. | 2026-11-30 |
| D4 | El tope semanal del tipo de diciembre es HorasJornadaSemana + HorasExtraSemana + 8 (hoy 44 + 12 + 8 = 64), con los valores de `api/malla-horaria/parametros`. Las 8 horas adicionales llevan el tipo a aprobación, pero no se muestran como extras: se muestran con un badge «Horario especial de diciembre». | Respuesta de la arquitecta. | 2026-11-30 |
| D5 | El tipo de diciembre siempre tiene 0 días de descanso: se trabajan los 7 días. | Respuesta de la arquitecta. | 2026-11-30 |
| D6 | La asignación del tipo de diciembre puede extenderse a la semana que cruza a enero. | Respuesta de la arquitecta; el límite exacto se define en la ronda 2. | 2026-11-30 |
| D7 | Las horas pendientes por compensar son las que pasan de HorasJornadaSemana + HorasExtraSemana, hasta 8. Ejemplo: jornada 42 + extras 12 = 54, tope 62; una semana de 62 h tiene 12 extras y 8 pendientes. Todo empleado con el tipo de diciembre aprobado queda pendiente por compensar. | Respuesta de la arquitecta (ronda 2). Precisa D4. | 2026-11-30 |
| D8 | La asignación empieza en diciembre y termina a más tardar el domingo de la semana que contiene el 1 de enero (2026-2027: el 3 de enero). El tipo se puede crear en cualquier fecha. | La arquitecta delegó la regla; es la lectura más simple de D6. | 2026-11-30 |
| D9 | La marca «Pendiente por compensatorio» se crea cuando se aprueba la malla y esta baja al CRM (`aprobar-mallaV2`). Si se rechaza, no queda marca. | Respuesta de la arquitecta. | 2026-11-30 |
| D11 | La marca nace cuando el Jefe Inmediato aprueba la malla y esta baja al CRM, como hoy. JS y JA aprueban el tipo de diciembre en su flujo actual. | El código asigna la aprobación de mallas al JI (`user_role.dart`); la arquitecta lo confirmó. Precisa D9. | 2026-11-30 |
| D12 | El tipo de diciembre se crea con una casilla propia, «Horario de diciembre», separada de Horario especial. Al marcarla, el tope sube (D4), los 7 días son laborales (D5) y el tipo siempre va a aprobación. | Respuesta de la arquitecta. | 2026-11-30 |
| D13 | El informe no va en la app y queda fuera de este REQ: será otra funcionalidad. Este REQ deja la marca guardada y consultable: empleado, asignación, tipo, desde, hasta, horas pendientes y fecha de aprobación. | Respuesta de la arquitecta. | 2026-11-30 |
| D14 | El tipo de diciembre acepta cualquier total de horas hasta el tope de D4. Todo empleado con la malla aprobada con ese tipo queda marcado, aunque sus horas pendientes sean 0. | La arquitecta remitió a la idea: «la asignación del tipo le debe dejar una marcación». Confirma D7. | 2026-11-30 |
| D15 | El badge «Horario especial de diciembre», con las horas pendientes, se muestra en la aprobación del tipo (JS y JA) y en la malla que aprueba el JI, en lugar de mostrar esas horas como extras. | Respuesta de la arquitecta. | 2026-11-30 |
| D16 | La asignación es por semanas de domingo a sábado, como hoy. Una semana es válida para el tipo de diciembre si al menos uno de sus días cae en diciembre. Para 2026-2027 valen desde la del 29 nov–5 dic hasta la del 27 dic–2 ene; se rechazan la del 22–28 nov y la del 3–9 ene. Revisa a D8. | El selector real solo elige semanas completas (`schedule_assignment_page.dart`); la arquitecta eligió «toca diciembre». | 2026-11-30 |
| D17 | «Horario de diciembre» desactiva «Horario especial» y «Horario con festivos»: no se combinan. | Evita el choque entre 0 descansos y los 2 descansos del festivo. | 2026-11-30 |
| D18 | El mínimo del tipo de diciembre es la jornada, como hoy (con jornada 42: de 42 a 62 h). | Solo cambia el tope. | 2026-11-30 |
| D19 | El selector de semanas avisa de una semana inválida y apaga «Confirmar» (hoy solo hay un aviso al guardar). Antes de aprobar la malla, el Jefe Inmediato ve una confirmación que dice que los empleados con el tipo de diciembre quedan «Pendiente por compensatorio». | Propuestas del mockup aprobadas por la arquitecta. | 2026-11-30 |
| D20 | El chip «Diciembre · N h pendientes» va cerrado por defecto y se despliega con la explicación al tocarlo, en creación, aprobación y consulta de tipos y en cada empleado de la malla del JI. Su color es cyan400 `#00B7D4` de AppColors, no morado. Precisa D15. | La arquitecta pidió que ocupe poco espacio y que no sea morado; el azul info ya se usa en «Nocturno» y «En proceso». | 2026-11-30 |
| D21 | Mockup aprobado: `docs/mockups/MH-001-horario-diciembre.html`. | Aprobación de la arquitecta. | 2026-11-30 |
| D22 | En la asignación, el aviso de semana inválida va en la lista de tipos: en una semana sin días de diciembre, los tipos de diciembre aparecen deshabilitados con la nota «Solo para semanas con días de diciembre». El selector de semanas queda como hoy. Revisa a D19 (parte del selector) y la pestaña 3 del mockup. | Hallazgo de `/implementar` T3: en la app la semana se elige antes que el tipo, así que el selector no puede saber si vendrá un tipo de diciembre. Decisión de la arquitecta. | 2026-11-30 |
| D23 | En el diálogo de creación, «Horario especial» y «Horario con festivos» van como dos switches en una sola fila, y «Horario de diciembre» va debajo, en una tarjeta propia con la nota «7 días sin descanso · tope +8 h». Revisa la forma de D12 (tres switches en columna) y la pestaña 1 del mockup. | La arquitecta vio tres switches en columna como demasiado; eligió la variante B del mockup. | 2026-12-01 |
| D24 | La tarjeta «Horario de diciembre» solo aparece del 1 de noviembre al 3 de enero; fuera de esas fechas se ven solo Especial y Festivos. Los tipos de diciembre ya creados siguen como hoy: visibles en Consultar tipos y deshabilitados en la asignación fuera de las semanas de diciembre (D22). Revisa la parte de D8 que permitía crearlo en cualquier fecha. | Respuesta de la arquitecta: en enero el tipo queda desactivado; la ventana cubre noviembre para dejarlo aprobado antes y la semana que cruza el año. | 2026-12-01 |
| D25 | El modal de creación se rediseña (diseño «Nuevo» de la pestaña 1 del mockup): hoja que sube desde abajo a todo el ancho; el resumen «Horas de la semana» (total, rango permitido, barra jornada/extras/pendientes, avisos y chip de diciembre) va después de la sección Tipo y, al hacer scroll, se queda pegado arriba (sticky) para verse mientras se configura. Orden: Información, Tipo (tarjetas Especial y Festivos lado a lado y la tarjeta de diciembre de D23/D24), resumen de horas y Semana (los 7 días en lista, cada uno se abre para editar y trae el botón «Copiar el {día} a los demás días», que copia el día abierto, como hoy). El botón principal dice «Crear tipo · N h». Revisa la pestaña 1 de D21 y precisa la forma de D23. | La arquitecta vio el modal actual con mucha información junta; pidió el resumen de horas arriba para verlo mientras configura. | 2026-12-01 |
| D10 | Fuera de alcance: programar o cerrar el compensatorio en enero y la liquidación. Este REQ crea el tipo de diciembre, la marca y el informe. | Respuesta de la arquitecta: el compensatorio se trabajará más adelante. | 2026-11-30 |
