# Plan · MH-001 · Malla horaria: crear un tipo de horario de temporada sin día de descanso y mostrar las horas por compensar aparte de las extras

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/MH-001-horario-diciembre.html` (pestaña 1, diseño «Nuevo») · **Aprobado:** 2026-11-30 · **Revisado:** 2026-12-03 (D26–D33: el back lo hace otro equipo)
> **Linaje:** `feature/MH-001` nace de `dev`: `flutter/MobileBaguer` → `origin/dev`. Tren: —.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** el back de temporada del otro equipo (spec §6) para verificar contra `connectionapi-dev`.
> **Reparto:** una persona
> **Base:** la rama ya tiene el front de la versión «diciembre» (`e8b88838`, `88bfcd7b`, `a31bb99b`, `d5437562`). Este plan lo ajusta; no se reescribe desde cero.

## Restricciones

- Los tipos sin «Horario de temporada» se comportan exactamente como hoy: mismo tope (jornada + extras), mismos descansos (1, o 2 con festivo), mismas extras y misma aprobación. Sin la opción, el request no lleva `esTemporada`.
- Nada fijo en el código: jornada y extras salen de `parametros`; fechas y horas adicionales, de `parametros?incluirTemporada=true` (D28). Se borra la constante 8.
- Los campos nuevos del API (`esTemporada`, `horasCompensar`, datos de temporada, mensaje de rechazo) se leen tolerando que falten: con el back viejo, la app se comporta como hoy y la tarjeta no aparece.
- Los nombres exactos de los campos de temporada en `parametros` están POR CONFIRMAR con el equipo de back: el modelo los lee en un solo lugar, para cambiarlos sin tocar el resto.
- Nada en `ConnectionAPI` (D26).
- La guardia de estilos (`test/architecture/estilos_test.dart`) no puede subir: sin `TextStyle(` nuevos.
- `test/` está en `.gitignore`: cada test nuevo se agrega con `git add -f`.
- No se toca `lib/data/auth/repositories/auth.dart`: tiene un cambio local que no es de este REQ.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «Al crear un tipo de horario, el modal tiene el diseño «Nuevo» del mockup: Información, Tipo, resumen de horas (que se queda pegado arriba al hacer scroll) y Semana con los días en lista desplegable, cada uno con «Copiar el {día} a los demás días» (D25).» | T2 |
| «Entre el domingo de la semana que contiene la fecha «desde» de la temporada y la fecha «hasta», el Jefe Inmediato ve, debajo de «Especial · Festivos», la tarjeta «Horario de temporada» y puede marcarla; fuera de esas fechas, o si el API no trae parámetros de temporada, la tarjeta no aparece (D29). Al marcarla, se apagan «Especial» y «Festivos», los 7 días quedan laborales y no se puede marcar descanso.» | T1, T2 |
| «Un tipo de temporada acepta entre la jornada y jornada + extras + horas adicionales (con 42/12/8: de 42 a 62 h), siempre va al flujo de aprobación y se envía con `esTemporada: true`, también al validar duplicados (D33).» | T1 |
| «Las horas que pasan de jornada + extras se muestran en el chip «Temporada · N h por compensar» y no como extras. El chip va cerrado por defecto, se despliega con la explicación al tocarlo y es de color cian.» | T1, T3 |
| «El chip aparece en la creación del tipo, en la aprobación y consulta de tipos (Jefe Superior y Jefe de Área) y en cada empleado de la malla que aprueba el Jefe Inmediato, con las horas por compensar que devuelve el API.» | T2, T3, T5 |
| «Cuando el API rechaza una asignación, la app muestra el motivo que devuelve (D31).» | T4 |
| «Antes de aprobar la malla, el Jefe Inmediato ve un aviso que nombra a los empleados con horario de temporada y sus horas por compensar (D32).» | T5 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1, T4 | T1 ∥ T4 | Tests de reglas, ventana y requests; criterio 7 con respuesta simulada |
| 2 | T2, T3, T5 | T3 ∥ T5 (T2 toca el mismo diálogo que T1) | Criterios 1–11 en tests; pantallas contra el mockup |

---

### Task 1: Tipo de temporada: bandera, parámetros, reglas y duplicados
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** opus · regla de dominio con fechas y parámetros
**Qué entrega:** La app lee los parámetros de temporada, decide si la opción «Horario de temporada» está disponible hoy, aplica el tope jornada + extras + horas adicionales y calcula las horas por compensar. Al crear, envía `esTemporada` y valida duplicados con la misma bandera.
**Files:**
- Modify: `lib/presentation/modules/rh/malla_horaria/models/schedule_type.dart` — `ReglaHorarioDiciembre` pasa a regla de temporada con las horas adicionales como dato (sin constante 8), ventana de D29 y textos «Temporada · N h por compensar».
- Modify: el modelo de parámetros y `malla_horaria_api_service.dart` / `malla_horaria_repository.dart` (+ interfaz) — `parametros?incluirTemporada=true`, lectura tolerante de desde, hasta y horas adicionales; llamada a `tipos-horario/validar-duplicado` con `esTemporada`.
- Modify: `lib/data/malla_horaria/models/create_schedule_type_request.dart`, `schedule_type_with_days_api_model.dart` — `esHorarioDiciembre` → `esTemporada` (solo se envía si es true); `horasCompensar` del API.
- Modify: bloc y evento de malla, `weekly_schedule_dialog.dart` y `schedule_creation_page.dart` en lo mínimo para usar la regla nueva (el rediseño visual es T2).
- Rename: `widgets/december_schedule_chip.dart` → chip de temporada con el texto nuevo.
**Contrato:** spec §6. Ventana: `domingo(semana de desde) ≤ hoy ≤ hasta`. Tope = jornada + extras + adicionales; por compensar = `min(adicionales, max(0, programadas − jornada − extras))`. `validar-duplicado` body: `{ "bodega": 1, "dias": [...], "esTemporada": true }` → id > 0 = duplicado.
**Costura de prueba:** `test/presentation/rh/malla_horaria/schedule_type_test.dart` (ajustar): 60 h → 12 extras y 6 por compensar; 63 h y 41 h rechazados; con 10 horas adicionales el tope es 64; ventana 28 nov ✗, 29 nov ✓, 3 ene ✓, 4 ene ✗; sin datos de temporada ✗. Test del request: sin la opción no lleva `esTemporada`.
**Verificación:** `flutter test test/presentation/rh/malla_horaria/`; contra `connectionapi-dev` cuando el back esté: `parametros?incluirTemporada=true` y crear un tipo de 60 h con `esTemporada`.
- [x] Hecha · evidencia: `3d303ccb` (malla 93/93; revisión de estándares y spec sin P0; corregidos: un solo punto de lectura de horas adicionales, tipo de temporada existente sin parámetros no tiene tope superior, fechas sin desfase por zona horaria). Nombres de campos de `parametros` y formato de `validar-duplicado` (día 1 = domingo, `HH:mm`) POR CONFIRMAR (OPS-MH-001-3). Decisiones: la tarjeta sigue visible al editar un tipo que ya es de temporada; `validar-duplicado` también para tipos normales. Pendiente: verificación contra `connectionapi-dev` (OPS-MH-001-2).

### Task 2: Rediseño del modal de creación
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** opus · reestructura de un widget grande sin romper el flujo
**Qué entrega:** El modal «Tipo de horario» se ve como el diseño «Nuevo» de la pestaña 1 del mockup: hoja a todo el ancho, secciones Información, Tipo (Especial y Festivos lado a lado, tarjeta «Horario de temporada» debajo), resumen de horas que se pega arriba al hacer scroll y Semana con los 7 días en lista desplegable y «Copiar el {día} a los demás días» dentro del día abierto. El botón principal dice «Crear tipo» (D34).
**Files:**
- Modify: `lib/presentation/modules/rh/malla_horaria/widgets/weekly_schedule_dialog.dart` — estructura nueva; las reglas y el guardado no cambian.
- Modify: `widgets/schedule_type_hours_summary.dart` si el resumen se reutiliza en la sección pegada.
**Contrato:** mockup, pestaña 1, diseño «Nuevo» (D25). Lo que el mockup no cambia (motivo y vigencia de Especial, horas de entrada/salida/almuerzo, festivos con 2 descansos, aviso de error al guardar) se conserva.
**Costura de prueba:** `test/presentation/rh/malla_horaria/weekly_schedule_dialog_december_test.dart` (renombrar a temporada): la tarjeta aparece solo dentro de la ventana; al marcarla se apagan Especial y Festivos y el descanso queda deshabilitado; abrir un día muestra «Copiar el miércoles a los demás días»; el botón muestra el total.
**Verificación:** `flutter test`; pantalla en dispositivo contra el mockup (R6), también un tipo normal y uno especial.
- [x] Hecha · evidencia: `442e04b1` (malla 118/118; revisiones sin P0; corregidos: guardado sin temporizador, el botón queda deshabilitado hasta que el bloc responde y no se guarda dos veces; encabezado, resumen y semana extraídos a widgets; `TextStyle(` del diálogo de 69 a 29). Decisiones: «Modificar tipo de horario» y «Guardar cambios · N h» al modificar (`esModificacion`); se conserva el diálogo «Confirmar y Crear» de dev; el diálogo deja seguir a un tipo normal por encima de jornada + extras y el bloc lo rechaza (máximo 54 h), como en dev; el cambio del criterio 5 del 2026-12-03 fue un error y se revirtió por la auditoría. Pendiente: pantalla en dispositivo contra el mockup (R6).

### Task 3: Chip de temporada en aprobación y consulta de tipos
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla y mapeo de campos
**Qué entrega:** El Jefe Superior y el Jefe de Área ven, en Aprobaciones y en Consultar tipos, el chip «Temporada · N h por compensar» con las `horasCompensar` del API, y las extras de esos tipos no incluyen esas horas.
**Files:**
- Modify: `lib/presentation/modules/rh/malla_horaria/pages/approval_flow_page.dart`, `widgets/schedule_type_hours_summary.dart` — `esTemporada` y `horasCompensar` del API; si `horasCompensar` falta, se calcula con la regla de T1.
**Contrato:** `GET bodegas/{bodega}/tipos-horario` con `"esTemporada": true, "horasCompensar": 6` por tipo (spec §6).
**Costura de prueba:** `test/presentation/rh/malla_horaria/approval_card_test.dart` (ajustar): tipo de temporada con `horasCompensar: 6` pinta el chip con 6 h y extras 12; tipo normal sin chip; sin `horasCompensar`, el cálculo local.
**Verificación:** `flutter test`; `GET` de tipos contra `connectionapi-dev` cuando el back esté; pantalla vista como JS y JA (pestaña 2 del mockup).
- [x] Hecha · evidencia: `a9e22839` (junto con T5, porque T3 renombra `HorasTipoHorario.pendientes` → `horasCompensar`, que usa el diálogo de T5; malla 129/129; revisiones sin P0 ni P1). `horasCompensar` distingue 0 del API de ausente; sin dato se calcula con la regla de T1. Rótulo «Horas por compensar» en el detalle; «Por compensar» solo en el resumen semanal de 4 columnas por espacio. Pendiente: `GET` de tipos contra `connectionapi-dev` (OPS-MH-001-2) y pantalla en dispositivo (R6).

### Task 4: Asignación con el motivo del rechazo del API
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · manejo de error acotado
**Qué entrega:** La lista de tipos de la asignación vuelve a ser la de hoy (sin deshabilitar por semana, D31). Cuando `POST` o `PUT asignacionesV2` rechaza, la app muestra el mensaje que devuelve el API y no da la asignación por guardada.
**Files:**
- Modify: `pages/schedule_assignment_page.dart`, `widgets/schedule_type_dropdown_items.dart` (quitar la regla de semanas o el archivo si queda sin uso), repositorio y bloc donde se lee la respuesta de `asignacionesV2`.
- Delete (test): `december_week_test.dart` si la regla se elimina.
**Contrato:** spec §6. Forma del mensaje de rechazo POR CONFIRMAR: se lee de los campos de mensaje que ya usa la app en sus errores del API; si no viene, un texto genérico.
**Costura de prueba:** test del repositorio o del bloc con respuesta de error simulada: el mensaje del API llega a la pantalla; respuesta OK sin cambios.
**Verificación:** `flutter test`; contra `connectionapi-dev` cuando el back esté: asignar un tipo de temporada en la semana 3–9 de enero → se ve el mensaje del API (criterio 7).
- [x] Hecha · evidencia: `7f873fc6` (malla 100/100; revisión de estándares con 2 P0 corregidos: vencer la espera o un estado inesperado ya no se toman como guardado). Decisión: «Asignar Malla» solo aprueba si el guardado se confirmó; cualquier fallo (rechazo, red, espera de 30 s vencida) avisa, recarga las asignaciones del servidor y no aprueba. El mensaje del API se muestra tal cual; HTML o 5xx sin mensaje → «No se pudo guardar la asignación.». Sin `success:false` (el controller responde 204). Se conserva `schedule_type_dropdown_items.dart` sin la regla de semanas para no sumar `TextStyle(`. Pendiente: criterio 7 contra `connectionapi-dev` (OPS-MH-001-2) y forma del mensaje (OPS-MH-001-3).

### Task 5: Malla del Jefe Inmediato: chip y aviso de temporada
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · textos y mapeo de campos
**Qué entrega:** En la malla que aprueba el Jefe Inmediato, cada empleado con tipo de temporada muestra el chip con las `horasCompensar` del API. Antes de «Aprobar Malla», el aviso nombra a esos empleados con sus horas por compensar, sin decir que quedan marcados (D32).
**Files:**
- Modify: `widgets/assignment_confirmation_dialog.dart` (textos de `MensajesPendienteCompensatorio` y diálogos), `models/employee_schedule_assignment.dart`, `lib/data/malla_horaria/models/historical_assignment_api_model.dart` — `esTemporada` y `horasCompensar`.
**Contrato:** `GET bodegas/{bodega}/asignaciones` con `esTemporada` y `horasCompensar` por asignación (spec §6). `aprobar-mallaV2` sin cambios.
**Costura de prueba:** `test/presentation/rh/malla_horaria/approve_malla_dialog_test.dart` (ajustar): con un empleado de temporada (6 h) y uno normal, el aviso nombra solo al primero y ningún texto dice «quedan marcados»; el chip solo en su fila.
**Verificación:** `flutter test`; pantalla vista según la pestaña 4 del mockup.
- [x] Hecha · evidencia: `a9e22839` (malla 129/129; revisiones sin P0 ni P1). Aviso «Horario de temporada» con «Estos empleados tienen horario de temporada:» y la lista «Nombre · N h por compensar»; sin «marcado», «Pendiente por compensatorio», «diciembre» ni «quedan registradas» (test sobre aviso, éxito, error y chip). Sin empleados de temporada, «Asignar Malla» sigue como en dev. Reglas de T4 intactas. Pendiente: pantalla en dispositivo contra la pestaña 4 (R6).

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-MH-001-2 | Back de temporada (spec §6) publicado en desarrollo para verificar la app, y en producción antes de publicarla | equipo de back | antes |
| OPS-MH-001-3 | Confirmar con el equipo de back los nombres de los campos de temporada en `parametros`, la forma del mensaje de rechazo de `asignacionesV2` y si ya hay una rama de la app que llame `validar-duplicado` (D33) | arquitecta | antes de cerrar T1 y T4 |

*Quedan sin efecto OPS-MH-001-0 (acceso a la base) y OPS-MH-001-1 (`migracion.sql`), por D26.*

## Riesgos residuales

- Si los nombres de los campos de `parametros` no coinciden con los que lea la app, la tarjeta no aparece: el cambio queda en un solo modelo (restricción 4).
- La ventana usa la fecha del dispositivo; un teléfono con la fecha mal puede mostrar u ocultar la tarjeta. El back igual rechaza asignar fuera de fechas.
- El cálculo de extras de los procedimientos ya está marcado como dudoso (`BACKEND_HORASEXTRAS_BUG.md`).
- Los remotos de los repos responden «Repository not found» desde el 2026-12-02: las ramas locales pueden estar desactualizadas y no se puede hacer push hasta recuperar el acceso.
