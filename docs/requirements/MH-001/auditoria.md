# Auditoría MH-001 — Malla horaria: tipo de horario de temporada y horas por compensar

> Auditor: Claude Code / Opus 5.5 (`claude-opus-5-5`), subagente `auditor` con contexto limpio · Fecha: 2026-12-03
> Implementó: Claude Code / Opus (orquestador), con ejecutores opus y sonnet según el plan · HEAD: `a9e22839`
> Sesgo declarado: la implementación y la auditoría usan la misma familia de modelo. La sesión es distinta y no hereda contexto.
> Panel: R1 funcional, R2 bugs, R3 calidad (diff grande en un módulo compartido), R4 defensivo (guardar asignaciones y aprobar malla), R6 fidelidad de interfaz (hay mockup), R7 seguridad (formulario de entrada). No entra R5: el diff no tiene SQL (D26). R1 y R3 se corrieron en dos subagentes de solo lectura (`revisor-spec` y `revisor-estandares`). Cada hallazgo suyo se volvió a verificar en el código antes de entrar aquí.
> Contraste: `spec.md` (D1–D33, criterios 1–11) + `plan.md` (T1–T5) + mockup `docs/mockups/MH-001-horario-diciembre.html` · Fidelidad de interfaz: **NO VERIFICADA → `/qa`**
> Base auditada:
> - `worktrees/MH-001/flutter/MobileBaguer` (`feature/MH-001` contra `origin/dev` local; merge-base `362d30d3`). Sin `fetch`: el remoto no responde.
> - Fuera de la auditoría: `lib/data/auth/repositories/auth.dart` y `.env`, que son cambios locales ajenos y no están commiteados.

## Veredicto: APPROVED

**NO VERIFICADO:** la parte visual (R6) y todo lo que depende del back de temporada. OPS-MH-001-2 sigue pendiente, así que no hubo verificación contra `connectionapi-dev`. Tampoco se pudo levantar la app en un dispositivo. Ambas quedan como pendientes para `/qa`, no como fallas (ver §Limitaciones). Desde que se ramificó, `origin/dev` local avanzó 33 commits, todos de cartera-proveedores e ia-producto. Ninguno toca malla horaria y `git merge-tree` no da conflictos.

La app cumple lo que pide la spec y lo que entrega el plan:
- La regla de temporada (tope = jornada + extras + adicionales, mínimo = jornada, horas por compensar, extras mostradas) usa los parámetros del API y no tiene ninguna constante 8.
- La ventana D29 compara fechas y está probada con los cuatro bordes.
- `esTemporada` solo se envía cuando es true, tanto al crear como en `validar-duplicado`.
- El chip cian va cerrado por defecto en las tres pantallas.
- La lista de tipos de la asignación ya no deshabilita por semana, y se muestra el motivo del rechazo (D31).
- El aviso previo a aprobar no promete marca (D32).

No quedan P0 ni P1. Los cuatro P1 que propusieron los revisores bajan a P2 por la rúbrica: ninguno tiene una request o un test real que lo dispare, porque el back no está publicado y la forma de sus respuestas está POR CONFIRMAR (OPS-MH-001-3). Para corregir ahora recomiendo tres P2: el **criterio 5 de la spec**, la **tarjeta de temporada al modificar y clonar** y el **motivo de rechazo en texto plano**.

## Hallazgos

### P2 — Spec: el criterio 5 «corregido» describe mal cómo funciona hoy `dev` (GAP DE SPEC introducido en esta entrega) · recomendado

**Archivos:**
- `docs/requirements/MH-001/spec.md` §3 criterio 5 (cambiado en el commit `bc496e2` del workspace)
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:872-893` (REGLA 4, igual a `362d30d3:…/malla_horaria_bloc.dart:807-821`)
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:1260-1263` (`requiresApprovalLogic` solo en (mínimo, mínimo + extras])
- `lib/presentation/modules/rh/malla_horaria/widgets/weekly_schedule_dialog.dart:853-855` (solo un `print` «Será enviado a flujo de aprobación»)

**Qué pasa:** antes, el criterio 5 decía «se rechaza como hoy (tope 54 h)». En el cierre de la implementación se cambió a «pasa de jornada + extras (54 h), así que va al flujo de aprobación con el aviso actual». El código, tanto en `dev` como en la rama, se comporta distinto. Un tipo normal de 60 h pasa el diálogo y llega a «Confirmar y Crear», pero el bloc lo rechaza con «Las horas semanales (60 h) exceden el máximo permitido (54 h)». Nunca va a aprobación. El código está bien, porque es idéntico a `dev` y respeta la restricción 1 del plan. La spec, no.

**Impacto real:** en `/qa` alguien va a probar el criterio 5 esperando que el tipo vaya a aprobación y va a ver un rechazo. La nota de T2 en `plan.md` («un tipo normal por encima de jornada + extras sigue yendo a aprobación») repite el mismo error. Ningún test cubre el bloc con un tipo normal de 60 h: `weekly_schedule_dialog_temporada_test.dart:414` se detiene en la confirmación del diálogo.

**Fix esperado:** devolver el criterio 5 a «se rechaza como hoy (tope 54 h) y el request no lleva `esTemporada`» y corregir la nota de T2. Opcional: un test del bloc con un tipo normal de 60 h que espere `MallaHorariaError` sin `esTemporada`.

---

### P2 — Modificar y clonar: la tarjeta «Horario de temporada» aparece donde no debe y su cambio se ignora · recomendado

**Archivos:**
- `lib/presentation/modules/rh/malla_horaria/widgets/weekly_schedule_dialog.dart:333-339` (`_opcionTemporadaVisible = initialEsTemporada || opcionDisponible(...)`)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_creation_page.dart:608-668` (modificar: `_lastAttemptedTemporada = schedule.esTemporada`; `UpdateScheduleTypeEvent` no lleva la bandera)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_assignment_page.dart:3699-3740` (modificar desde la asignación, el mismo caso)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_creation_page.dart:241-254` (`_cloneScheduleType` pasa `initialEsTemporada: schedule.esTemporada` y crea un tipo nuevo)
- Contraste: `approval_flow_page.dart:2798-2810` sí bloquea el cambio con «No se puede cambiar el horario de temporada al modificar el tipo»
- `spec.md` D29 y criterio 9

**Qué pasa:**
1. **Modificar.** Dentro de la ventana, la tarjeta aparece también al editar un tipo normal. Si se marca, el diálogo valida con las reglas de temporada (tope 62 h, sin descanso), pero el bloc guarda con la bandera anterior (`scheduleAnterior.esTemporada`, `malla_horaria_bloc.dart:1677`).
   - Con 50 h, el tipo se guarda como normal, sin chip y sin aviso.
   - Con 56 h, el bloc lo rechaza con «máximo 54 h».
   - Al revés, desmarcar la tarjeta de un tipo de temporada se ignora sin avisar.

   El flujo de Aprobaciones ya trae la guarda. Las otras dos entradas a «Modificar» no la tienen.
2. **Clonar.** Al clonar un tipo de temporada, la tarjeta aparece marcada aunque hoy esté fuera de la ventana (por ejemplo, el 4 de enero). Así se crea un tipo de temporada nuevo fuera de las fechas, contra D29. El bloc solo lo frena si `parametros` no trae temporada (`malla_horaria_bloc.dart:752-762`).

**Impacto real:** el usuario ve un control que no hace lo que muestra. No se guarda un dato incoherente: el bloc aplica la regla de la bandera real, y el back rechaza asignaciones fuera de fechas. Solo se reproduce cuando el back mande los parámetros de temporada.

**Fix esperado:** al modificar, mostrar la tarjeta solo si el tipo ya es de temporada, y en modo lectura (o aplicar la misma guarda de `approval_flow_page`). Al clonar, usar `opcionDisponible` para decidir si la tarjeta se ve y llega marcada.

---

### P2 — Asignación: si el API rechaza con texto plano, se muestra el mensaje genérico (criterio 7) · recomendado

**Archivos:**
- `lib/data/malla_horaria/datasources/malla_horaria_api_service.dart:1215-1220` (`data is Map ? _extraerMensaje(data) : null`)
- `lib/data/malla_horaria/datasources/malla_horaria_api_service.dart:884-899` (`_extraerMensaje` sí lee String)
- `test/presentation/rh/malla_horaria/asignacion_rechazada_test.dart:137` (fija ese comportamiento)
- `spec.md` §6 (la forma del mensaje está POR CONFIRMAR) y D31

**Qué pasa:** para no mostrar un HTML de proxy, solo se lee el motivo cuando el cuerpo es JSON. Si el back responde `BadRequest("La semana está fuera de la temporada")`, Dio entrega un String y el Jefe Inmediato ve «No se pudo guardar la asignación.». En ASP.NET esa forma es habitual.

**Impacto real:** el criterio 7 falla si el otro equipo elige texto plano. Mientras OPS-MH-001-3 no esté cerrado no se puede saber.

**Fix esperado:** aceptar un String no vacío que no empiece con `<` y no sea muy largo, y conservar el genérico para HTML. También se puede cerrar con back que el rechazo sea JSON `{ "mensaje": … }` y dejarlo anotado en la spec.

---

### P2 — Aprobar malla con empleados de temporada: se pierde el aviso que devuelve el API

**Archivos:**
- `lib/presentation/modules/rh/malla_horaria/widgets/assignment_confirmation_dialog.dart:870-886` (`desenlace`: `if (resultado.aprobada) return (exito: true…)` sin mirar `mensaje`)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_assignment_page.dart:1325-1345` (con temporada solo se ve «Malla aprobada»)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_assignment_page.dart:1347-1358` (sin temporada, el mensaje sale en un toast, como en dev)
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:3307` (`AprobarMallaResultado(mensaje: mensaje, aprobada: true)`)

**Qué pasa:** cuando `aprobar-mallaV2` responde 2xx con un `message`, la rama normal lo muestra. La de temporada lo descarta y dice «La malla bajó al CRM. Horario de temporada: …».

**Impacto real:** el JI deja de ver una advertencia del API (por ejemplo, empleados sin jefe), pero solo en las mallas que tienen empleados de temporada. No está confirmado que el API mande avisos con 2xx; el docstring de `aprobarMalla` lo da como posible.

**Fix esperado:** si `aprobada` y `mensaje != null`, mostrar el mensaje en el diálogo de éxito o en el toast de siempre, además de los nombres.

---

### P3 — Lectura de campos nuevos poco tolerante a tipos distintos

**Archivos:**
- `lib/data/malla_horaria/models/schedule_type_with_days_api_model.dart:83-84`, `historical_assignment_api_model.dart:113-114`, `presentation/.../models/employee_schedule_assignment.dart:103-104` (`as bool?`, `as num?`)
- `lib/presentation/modules/rh/malla_horaria/models/schedule_parameter.dart:90-105` (fechas: solo ISO `aaaa-mm-dd` o un número `aaaammdd`; el texto `"20261201"` o `"01/12/2026"` da null)

**Qué pasa:** si el back manda `esTemporada: 1` o `horasCompensar: "6"`, el `TypeError` tumba la carga de toda la lista de tipos o de asignaciones, también la de los normales. Una fecha en otro formato oculta la tarjeta sin dar error. `esFestivo` ya tenía el mismo patrón, así que hay precedente.

**Fix sugerido:** leer `esTemporada` como `== true || == 1` y `horasCompensar` con `num.tryParse` sobre `toString()`. En OPS-MH-001-3, cerrar los tipos y el formato de fecha.

---

### P3 — `agregarYEsperar` sin tope: el botón puede quedar en «Creando…»

**Archivos:**
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_espera.dart:11-17`
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:712` (sale sin emitir), `:718-733` (lanza si faltan `HorasJornadaSemana`/`HorasExtraSemana`; es PREEXISTENTE, pero antes no había espera)

**Qué pasa:** hay rutas en las que el bloc no emite `Success`/`Error` y el spinner no termina. Además, un `Success`/`Error` de otro evento concurrente cumple la espera antes de tiempo. Se mitiga porque la X del encabezado queda fuera del `IgnorePointer` (`weekly_schedule_dialog.dart:1748-1758`) y deja cerrar.

**Fix sugerido:** un `timeout` de 30 s en `agregarYEsperar`, igual que `ResultadoGuardadoAsignaciones.esperar`, y emitir un `MallaHorariaError` en la salida de la línea 712.

---

### P3 — Guardar asignaciones: avisos tardíos y guardado parcial

**Archivos:**
- `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:224-243` (el `Completer` se cumple en el `finally`, después de `await registrarLogAuditoria`)
- `lib/data/malla_horaria/repositories/malla_horaria_repository.dart:272-284` (si el PUT pasa y el POST se rechaza, queda guardado parcial)
- `lib/presentation/modules/rh/malla_horaria/pages/schedule_assignment_page.dart:1241-1262` (cuando vencen los 30 s, se recarga mientras el bloc sigue guardando)

**Qué pasa:** el rechazo llega tarde si el log de auditoría tarda. Con PUT bien y POST rechazado, el aviso dice que no se guardó, aunque una parte sí se guardó. La recarga posterior muestra lo que realmente quedó, y no se aprueba.

**Fix sugerido:** cumplir el `Completer` antes del log. En el aviso, decir «no se guardó todo».

---

### P3 — Al aprobar un tipo de temporada, `horasExtra` cambia

**Archivos:** `lib/presentation/modules/rh/malla_horaria/pages/approval_flow_page.dart:2521`, `:3528` (`_calculateOvertimeHours` → `HorasTipoHorario.extras`)

**Qué pasa:** en los tipos de temporada, el payload de aprobar tipo ahora lleva extras sin las horas por compensar (12 en vez de 18 para un tipo de 60 h). En los tipos normales el valor es el mismo que en dev (verificado contra `362d30d3:…/approval_flow_page.dart:3663-3687`). Va en línea con la spec, pero no está acordado con back.

**Fix sugerido:** sumarlo a OPS-MH-001-3.

---

### P3 — `validar-duplicado` también para tipos normales con un contrato sin confirmar

**Archivos:** `lib/presentation/modules/rh/malla_horaria/bloc/malla_horaria_bloc.dart:955-975`; `lib/data/malla_horaria/models/validar_duplicado_tipo_horario_request.dart:30-50` (`horaInicio`/`horaCierre`, día 1 = domingo)

**Qué pasa:** es una decisión de T1 anotada en el plan, y D33 no la restringe a temporada. Si la llamada falla, la creación sigue con id 0 (verificado), así que un back viejo no bloquea. El riesgo es otro: si el back interpreta los campos distinto y responde un id > 0 por error, bloquea la creación de tipos normales con «Ya existe un tipo…».

**Fix sugerido:** confirmar los nombres de campos y el día 1 en OPS-MH-001-3 antes de publicar. Mientras no se confirme, se puede limitar la llamada a `esTemporada`.

---

### P3 — Calidad (R3)

- La regla de extras y horas por compensar se calcula dos veces: `HorasTipoHorario.de` (`widgets/schedule_type_hours_summary.dart:27-72`) y `ResumenHorasTipo` (`widgets/resumen_horas_tipo.dart`). Además, `schedule_type_hours_summary.dart` mezcla un modelo de cálculo con dos widgets.
- `HorasTipoHorario.de` se llama sin `horasAdicionalesTemporada` en `schedule_type_hours_summary.dart:~119` y en `approval_flow_page.dart:~762`. Si el API omite `horasCompensar`, el cálculo local no se recorta.
- El diálogo duplica estado con `_diaAbierto` y `_selectedDayIndex`. `schedule_type_dropdown_items.dart` quedó como una extracción de un solo uso.
- `_resumenesAprobacion` y el cableado del aviso D32 (`schedule_assignment_page.dart:1136-1162`, `1458-1500`) no tienen test de página; solo se prueba el widget.

## Verificaciones ejecutadas

- Revisión estática, con el diff `362d30d3...HEAD` (42 archivos, +6453/−1562) comparado con `git show 362d30d3:<ruta>`:
  - Regla y ventana: `models/schedule_type.dart` (`ReglaHorarioTemporada`) y `models/schedule_parameter.dart` (`ParametrosTemporada`).
  - Diálogo `widgets/weekly_schedule_dialog.dart`: `_alternarTemporada`, `_rangoTemporada`, `_showConfirmationDialog`, `_guardar` y `_cambiarDescanso`.
  - Bloc: `_onCreateScheduleType`, `_onUpdateScheduleType`, `_onSaveBatchAssignments` y `_onAprobarMalla`. Además, `malla_horaria_espera.dart`.
  - Datos: `malla_horaria_api_service.dart` (`validarDuplicadoTipoHorario`, `getParametros?incluirTemporada=true`, `_rechazoDeAsignacion`), el repositorio y los modelos API.
  - Páginas: `schedule_creation_page.dart`, `schedule_assignment_page.dart` y `approval_flow_page.dart`. Widgets: `chip_temporada.dart` (cerrado por defecto, `AppColors.cyan400` = `0xFF00B7D4`) y `assignment_confirmation_dialog.dart`.
  - Búsqueda de `diciembre|december|esHorarioDiciembre` en malla horaria: no quedan textos para el usuario. Tampoco queda la constante 8 en la regla.
- Guardia de estilos: conté `TextStyle(` por archivo tocado y lo comparé con `linea_base.dart`. Los 8 widgets nuevos tienen 0. approval_flow pasa de 88 a 84, schedule_assignment de 58 a 56 y weekly_schedule_dialog de 69 a 29, todos iguales a la línea base.
- Validación sintáctica: `flutter analyze` sobre los archivos tocados da **0 errores**. Los warnings son de código PREEXISTENTE (`unused_*`, `print`, `withOpacity`); ninguno está en los archivos nuevos.
- Pruebas que corrí yo:
  - `flutter test --reporter expanded` (suite completa)
  - `flutter test test/presentation/rh/malla_horaria/`
- Validación contra BD real: no aplicó. No hay SQL en este REQ (D26).
- Validación contra el API: no aplicó (OPS-MH-001-2 pendiente).

## Resultado de pruebas

- Suite completa: **+455 −1** (456). Lo único rojo es `test/architecture/estilos_test.dart`: «sin TextStyle( nuevos en presentation/modules». Lo disparan archivos de `cartera/estadistica_recaudo`, `pcc/tracking` y `producto/pvp`; ninguno es de malla ni está en el diff de la rama. Es PREEXISTENTE.
- Malla horaria: **129/129** pasan.
- No ejecuté `estilos_test` sobre un checkout de `origin/dev`. La conclusión de PREEXISTENTE sale de que ninguno de los archivos que lo disparan está en el diff.

## Limitaciones de verificación

- **R6, fidelidad de interfaz: NO VERIFICADA.** No hubo dispositivo ni emulador. Solo comparé por lectura de código: secciones Información / Tipo / resumen pegado (`PinnedHeaderSliver`) / Semana, «Copiar el {día} a los demás días» y «Crear tipo · N h» coinciden con la pestaña 1. Queda para `/qa`, a 390 px y en dispositivo, con datos de prueba:
  1. Creación «Nuevo» con un tipo normal, uno especial (motivo y vigencia), uno con festivos (2 descansos) y uno de temporada (60 h, 63 h y 41 h). Revisar que el resumen se quede pegado al hacer scroll.
  2. La misma creación al modificar, clonar y reparar (`esModificacion`: «Modificar tipo de horario», «Guardar cambios · N h»).
  3. Aprobaciones y Consultar tipos como JS y como JA (pestaña 2): chip cerrado y abierto, y extras sin las horas por compensar.
  4. La malla del JI (pestaña 4): chip por empleado, aviso «Horario de temporada» antes de «Aprobar Malla», carga y diálogo «Malla aprobada».
  5. Asignación con el motivo del rechazo (criterio 7).
- **Contra `connectionapi-dev`: NO VERIFICADO (OPS-MH-001-2).** Quedan pendientes:
  - `GET parametros?incluirTemporada=true`: nombres y formato de `FechaDesdeTemporada`, `FechaHastaTemporada` y `HorasAdicionalesTemporada`.
  - `POST tipos-horario` con `esTemporada: true` y 60 h (criterio 2).
  - `POST tipos-horario/validar-duplicado` con `esTemporada` (criterio 11, formato día 1 = domingo, `HH:mm`).
  - `GET bodegas/{b}/tipos-horario` y `GET bodegas/{b}/asignaciones` con `esTemporada` y `horasCompensar` (criterios 6 y 8).
  - `POST`/`PUT asignacionesV2` en la semana del 3 al 9 de enero de 2027 (criterio 7, forma del mensaje).
  - `parametros` sin temporada (criterio 10).
- No se hizo `fetch` del remoto, porque responde «Repository not found». Puede que `origin/dev` local no sea el último `dev`.

## Riesgos residuales

1. Si los nombres de campos de `parametros` o el formato de fecha no coinciden con lo que lee la app, la tarjeta de temporada no aparece y no hay error. El cambio queda en `ParametrosTemporada`.
2. Si `validar-duplicado` interpreta el body distinto, puede bloquear la creación de tipos normales (P3 de arriba).
3. La ventana usa la fecha del dispositivo. El back rechaza igual las asignaciones fuera de fechas.
4. Un tipo de temporada que ya existe no tiene tope superior cuando `parametros` no trae temporada (decisión de T1, en «No reabrir»).
5. «Asignar Malla» ya no aprueba si el guardado no se confirmó en 30 s. Aplica también a las mallas normales (decisión de T4) y conviene que `/qa` lo pruebe con red lenta.

---

# Correcciones post-auditoría

> Completar esta sección solo cuando se ejecute `/post-auditoria`.

## Mapeo Hallazgo → Cambio → Archivo(s) → Evidencia

| # | Sev | Cambio aplicado | Archivo(s) | Evidencia |
|---|---|---|---|---|
| 1 | P2 | Criterio 5 devuelto a «se rechaza como hoy (tope 54 h) y el tipo no se crea»; nota de T2 corregida | `spec.md`, `plan.md` | Commit de docs de la sesión, 2026-12-03 |
| 2 | P2 | Al modificar, la tarjeta solo se ve si el tipo ya es de temporada y en solo lectura; al clonar, solo dentro de la ventana | `weekly_schedule_dialog.dart`, `schedule_creation_page.dart` | `896d7587`; 4 tests «modificar y clonar» |
| 3 | P2 | Motivo de rechazo en texto plano (no vacío, sin `<`, hasta 300 caracteres); HTML o vacío → genérico | `malla_horaria_api_service.dart` | `896d7587`; `asignacion_rechazada_test.dart` |
| 4 | P2 | El aviso de `aprobar-mallaV2` se muestra también en mallas con empleados de temporada | `assignment_confirmation_dialog.dart` | `896d7587`; 2 tests en `approve_malla_dialog_test.dart` |
| 5 | P3 | Lectura tolerante de `esTemporada`, `horasCompensar` y fechas de temporada | `lib/core/utils/lectura_json.dart` y 3 modelos, `schedule_parameter.dart` | `896d7587`; `lectura_tolerante_test.dart` |
| 6 | P3 | Tope de 30 s en `agregarYEsperar` y error en la salida silenciosa del bloc | `malla_horaria_espera.dart`, `malla_horaria_bloc.dart`, diálogo | `896d7587`; `malla_horaria_espera_test.dart` |

## Pruebas ejecutadas

## Riesgos residuales

---

# Re-auditoría 1 (final)

> Auditor: Claude Code / Opus 5.5 (`claude-opus-5-5`), subagente `auditor` con contexto limpio · Fecha: 2026-12-03
> Diff verificado: `git diff a9e22839 896d7587` en `worktrees/MH-001/flutter/MobileBaguer` (17 archivos, +578/−43), más los cambios sin commitear de `spec.md` y `plan.md` en el workspace. Fuera: `lib/data/auth/repositories/auth.dart` y `.env` (ajenos).
> Mandato: solo los hallazgos que la post-auditoría debía cerrar y las regresiones de sus correcciones. La sección «Correcciones post-auditoría» de arriba está vacía; el mapeo sale del commit `896d7587` y de su mensaje.

## Hallazgo → Estado → Evidencia

| # | Sev | Hallazgo | Estado | Evidencia |
|---|---|---|---|---|
| 1 | P2 | Criterio 5 de la spec mal descrito | **Resuelto** | `spec.md:32`: «Dado un tipo sin la opción, cuando se programan 60 h, entonces se rechaza como hoy (tope 54 h) y el tipo no se crea». El resumen (`spec.md:10`) también dice que se rechaza si pasa del tope. La nota de T2 (`plan.md:70`) ahora dice que el bloc lo rechaza (máximo 54 h) como en dev, y que el cambio del 2026-12-03 se revirtió. Coincide con la REGLA 4 del bloc. No se agregó el test opcional del bloc con un tipo normal de 60 h. Los cambios siguen sin commitear en el workspace. |
| 2 | P2 | Tarjeta de temporada al modificar y clonar | **Resuelto** | `weekly_schedule_dialog.dart:338-345`: al modificar, la tarjeta solo se ve si el tipo ya es de temporada. Al crear o clonar, solo dentro de la ventana. `:2009-2066`: al modificar, la tarjeta es de solo lectura (`onTap` y `alCambiar` en null, subtítulo «No se cambia al modificar el tipo»). `:110-113`: un clon fuera de la ventana llega como tipo normal. Las tres entradas a «Modificar» pasan `esModificacion: true` (`schedule_creation_page.dart:611`, `schedule_assignment_page.dart:3705`, `approval_flow_page.dart:2777`). Especial y Festivos siguen deshabilitados mientras `_esTemporada` (`:2077`), así que no hay otra forma de cambiar la bandera. Cuatro tests nuevos en `weekly_schedule_dialog_temporada_test.dart` (grupo «modificar y clonar»), en verde. |
| 2a | — | Desviación: el diálogo reabierto tras un error pasa `esModificacion: _scheduleBeingRepaired != null` | **Correcta** | `schedule_creation_page.dart:2676`. Es la misma condición que decide, en el mismo `onSave` (`:2733`), entre `UpdateScheduleTypeEvent` y `CreateScheduleTypeEvent`. El modo del diálogo queda alineado con lo que se guarda: al reparar es modificación (título «Modificar tipo de horario», bandera de solo lectura, y el bloc usa `scheduleAnterior.esTemporada`); al crear o clonar es creación. Con `true` fijo, un error al crear dejaría la bandera bloqueada; con `false` fijo, volvería el hallazgo 2 en la reparación. |
| 3 | P2 | Motivo de rechazo en texto plano | **Resuelto** | `malla_horaria_api_service.dart:1216-1236`: se acepta un String no vacío, que no empiece con `<` y de hasta 300 caracteres (`_esMotivoEnTextoPlano`). `_extraerMensaje` ya leía String. Cinco tests nuevos en `asignacion_rechazada_test.dart` (texto plano, 300 y 301 caracteres, HTML con espacios, vacío), en verde. |
| 4 | P2 | Aviso del API al aprobar una malla con temporada | **Resuelto** | `assignment_confirmation_dialog.dart:872-895`: `desenlace` devuelve `aviso: resultado.mensaje` cuando se aprueba. `MallaAprobadaTemporadaDialog` lo muestra debajo de los nombres (`:951-961`). `schedule_assignment_page.dart:1338-1341` lo pasa. Dos tests nuevos en `approve_malla_dialog_test.dart`, en verde. |
| 5 | P3 | Lectura poco tolerante de campos nuevos | **Resuelto** | `lib/core/utils/lectura_json.dart` (`leerBanderaJson`, `leerNumeroJson`) se usa en los tres modelos que leen JSON del API. `ParametrosTemporada._fecha` acepta `aaaammdd` en texto y `dd/mm/aaaa`. Las lecturas `as bool?`/`as double?` que quedan (`malla_horaria_bloc.dart:3151-3152`, `schedule_type.dart:335-336`) se hacen sobre mapas internos ya tipados por los modelos API. `lectura_tolerante_test.dart`, en verde. |
| 6 | P3 | `agregarYEsperar` sin tope | **Resuelto** | `malla_horaria_espera.dart:12-29`: tope de 30 s con `TimeoutException`. `weekly_schedule_dialog.dart:1640-1660`: atrapa el timeout, libera el botón y avisa. `malla_horaria_bloc.dart:712-721`: la salida sin datos de tienda ahora emite `MallaHorariaError`. Los siete llamadores de `agregarYEsperar` devuelven el future al `onSave`. Tres tests en `malla_horaria_espera_test.dart` y uno de widget, en verde. La excepción PREEXISTENTE por parámetros faltantes (`:727-742`) sigue sin emitir, pero ya no deja el botón colgado. |
| 7 | P3 | Guardar asignaciones: avisos tardíos y guardado parcial | Sin cambios (residual) | No se tocó. Es P3 y no estaba marcado para cerrar. |
| 8 | P3 | `horasExtra` al aprobar un tipo de temporada | Sin cambios (OPS-MH-001-3) | Fix sugerido: acordarlo con back. No es código. |
| 9 | P3 | `validar-duplicado` también para tipos normales | Sin cambios (OPS-MH-001-3) | Confirmar el contrato con back antes de publicar. |
| 10 | P3 | Calidad (R3) | Sin cambios (residual) | Sin cambios. No reabre. |

## Pruebas ejecutadas (re-auditoría)

Las corrí yo en el worktree, con HEAD `896d7587`:
- `flutter test test/presentation/rh/malla_horaria/`: **156/156** pasan (antes 129; los 27 nuevos son los de esta corrección).
- `flutter test test/architecture/`: **+16 −1**. El único rojo es `estilos_test.dart` «sin TextStyle( nuevos en presentation/modules», el mismo PREEXISTENTE de la auditoría. Lo disparan `cartera/estadistica_recaudo`, `pcc/tracking`, `producto/pvp` y `rh/activacion_contratos`, y ninguno está en `git diff 362d30d3 896d7587`. `capas_test` pasa con el archivo nuevo de `lib/core/utils`.
- `flutter analyze` sobre los 17 archivos del diff: **0 errores**. Los avisos son los PREEXISTENTES; ninguno está en `lectura_json.dart`, `malla_horaria_espera.dart` ni en los tests nuevos.
- `TextStyle(`: los cuatro widgets y páginas tocados tienen el mismo conteo que en `a9e22839` (63, 56, 29, 15).
- `pubspec.lock` no cambió (md5 antes y después).

## Verificaciones y limitaciones

- Revisé por lectura de código las tres entradas a «Modificar», la clonación, la reparación y la reapertura tras un error. También el bloqueo de Especial y Festivos con temporada, y el flujo `onSave` → `agregarYEsperar` → `_guardar`.
- Siguen **NO VERIFICADOS** y pendientes para `/qa`, igual que en la auditoría:
  - R6 en dispositivo. Además: la tarjeta de solo lectura al modificar un tipo de temporada, y el aviso del API dentro de «Malla aprobada».
  - Todo lo que depende de `connectionapi-dev` (OPS-MH-001-2). Además: la forma del rechazo de `asignacionesV2` (JSON o texto) y el formato de las fechas de temporada.

## Riesgos residuales (post-corrección)

Las correcciones no introducen regresiones P0/P1. Quedan como residuales:
1. **P3, introducido por la corrección.** `dd/mm/aaaa` supone que el día va primero. Si el back manda `MM/dd/yyyy` (cultura en-US), `12/01/2026` se lee como 12 de enero. La ventana queda mal sin dar error, cuando antes la tarjeta solo se ocultaba. Hay que cerrar el formato en OPS-MH-001-3.
2. **P3, el timeout lo hace más probable.** Después de los 30 s, el aviso invita a revisar la lista. Si el bloc termina más tarde, el listener de `schedule_creation_page.dart:1029-1062` hace un `Navigator.pop()` sin condición. Si el usuario ya cerró el diálogo, ese pop puede sacarlo de la página. Antes ya pasaba lo mismo si se cerraba con la X.
3. **P3.** La salida nueva de `_onCreateScheduleType` sin datos de tienda emite `MallaHorariaError` y no vuelve a emitir un `CombinedStoreDataState`, porque no lo hay. La página lo muestra como snackbar. No vi una ruta normal que llegue ahí con el diálogo abierto.
4. **P3, cosmético.** Si `aprobar-mallaV2` manda un texto de éxito en `message`, se ve en color de advertencia dentro de «Malla aprobada».
5. **P3, PREEXISTENTE (igual en `362d30d3`).** `_showCloneDialog` no limpia `_scheduleBeingRepaired`. Si falla una reparación, se clona otro tipo y ese clon falla, la reapertura hace `Update` sobre el tipo reparado. Con la desviación 2a, el diálogo al menos se titula «Modificar».
6. Siguen los riesgos 1–5 de la auditoría y los P3 7–10 de la tabla.

## Veredicto final: APPROVED

No queda P0 ni P1 abierto. Los cuatro P2 quedaron resueltos con código y tests, y lo mismo dos de los P3. El criterio 5 y la nota de T2 están corregidos. La desviación de `esModificacion` en la reapertura es correcta. Lo visual y el contrato con back siguen para `/qa` y OPS-MH-001-2/3.
