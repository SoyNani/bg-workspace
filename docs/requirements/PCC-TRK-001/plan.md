# Plan · PCC-TRK-001 · Tracking: enviar el proyecto y un comentario al aprobar costos de cierre para que la API no rechace la aprobación

Sin spec ni tasks: nace como `/fix` sobre el módulo Tracking ya en producción (`flutter/MobileBaguer`), sin REQ previo en `docs/`.

## Ajustes post-entrega

### 2026-11-12 · 400 al aprobar o rechazar el control de cierre

- **Síntoma:** en Tracking, al dar «Aprobar» en costos ejecutados de algunos proyectos, la API responde 400 `{mensaje: El ID de proyecto debe ser mayor a 0}`. Petición observada (app 1.55.199): `{idAprobacion: 20282, estado: Aprobado}`.
- **Por qué solo algunos proyectos:** el botón solo aparece en proyectos con control de cierre pendiente (variación de costos sobre el parámetro). En todos ellos falla; los demás no pasan por esa llamada.
- **Causa:** `flutter/ConnectionAPI` commit `ee136cb` (2025-11-21) volvió obligatorios `idProyecto` y `comentario` en `POST produccion/tracking/control-cierre/aprobar` (`TrackingController.AprobarControlCierre`) y guarda el comentario con `APP_PCCTrackingControlCierreMensaje`. La app nunca se actualizó y seguía enviando solo `idAprobacion` y `estado`. Aprobar y rechazar fallaban igual.
- **Decisión del arquitecto:** se corrige en la app. Se envía `idProyecto` = `numeroProyecto` del estado del bloc (igual que conversación y prórroga en el mismo módulo) y `comentario` = el estado (`Aprobado` o `Rechazado`).
- **Cambio:** rama `fix/PCC-TRK-001` de `flutter/MobileBaguer` (desde `origin/dev`), commit `154851f8`. Toca 5 archivos de producto (api service, repositorio e implementación, casos de uso, bloc) porque el dato atraviesa las capas. El arquitecto lo ordenó por encima del límite de 3 de `/fix`. No hay lógica nueva.
- **Evidencia:** `test/data/pcc/tracking_control_cierre_api_service_test.dart` estaba en rojo antes del cambio (no existía `idProyecto`) y quedó en verde: 2/2, con el payload exacto de aprobar y rechazar. `flutter analyze` sobre tracking no reporta errores; los 4 warnings que muestra están en widgets que no se tocaron.
- **Fuera de alcance, visto de paso:**
  - El diálogo de rechazo pide «Motivo del rechazo» y lo descarta; el comentario que se envía es `Rechazado`.
  - El snackbar de éxito sale antes de la respuesta de la API.
  - `procesarControlCierre` (api service línea ~375) tiene el mismo payload incompleto, pero ningún evento lo dispara.
  - En ConnectionAPI hay dos handlers para `AprobarControlCierreCommand` (`AprobarControlCierreHandler` y `AprobarControlCierreCommandHandler`). MediatR resuelve uno solo, así que el mensaje puede no guardarse.
  - Las versiones de la app ya instaladas siguen fallando hasta que se publique una nueva.

### 2026-11-12 · Aprobado con 200, pero el botón no desaparece

- **Síntoma:** después del primer ajuste, la API responde 200 `{"mensaje": "Operación completada"}`. Al recargar, `controlCierre.aprobadoGerencia` sigue en `"No"` y siguen los botones Aprobar/Rechazar.
- **Causa:** la pantalla enviaba como `idAprobacion` el valor de `estadoAprobacion.first`. Esa lista trae aprobaciones de **costos** que ya están resueltas. En el proyecto 52293 eran la 20282 (aprobada el 21-ago por CARMEN ELISA) y la 20274 (aprobada el 20-ago). `APP_PCCTrackingControlCierreAprobar` no encontraba nada pendiente con ese ID y devolvía vacío. El texto «Operación completada» es el valor por defecto que pone el repositorio de ConnectionAPI cuando el procedimiento no devuelve nada. Además, la lista «Costos pendientes» descartaba el `idAprobacion` del elemento tocado. Xamarin sí lo usa: `ProduccionTrackingCostosViewModel` abre `ProduccionTrackingPage(proyecto.IdAprobacion, …)`.
- **Decisión:** el arquitecto delegó la regla con la condición de que «funcione y no dañe el flujo». Quedó así:
  - Desde «Costos pendientes» se usa el `idAprobacion` del elemento tocado.
  - Desde la búsqueda, el bloc consulta `costos-pendientes-aprobacion` y toma el pendiente de ese proyecto, prefiriendo el que tiene `esCierreOP = 1`.
  - Si no hay pendiente, avisa «Este proyecto no tiene una aprobación de cierre pendiente» y no llama a la API.
- **Cambio:** commit `088cc395` en `fix/PCC-TRK-001`, que toca `tracking_bloc.dart`, `tracking_page.dart` y `pending_approvals_modal.dart`.
- **Evidencia:** el test `test/presentation/pcc/tracking/tracking_bloc_control_cierre_test.dart` cubre 4 casos. Antes del cambio daba 3 en rojo y 1 en verde; después del cambio, 4 en verde. Junto con el test del payload suman 6/6. `flutter analyze` no da errores, y los 4 warnings que muestra ya existían antes.
- **Supuesto sin verificar:** que `esCierreOP = 1` marca el pendiente de control de cierre. No hay acceso a la base para leer el procedimiento. Si el proyecto tiene un solo pendiente, ese supuesto no importa.

### 2026-11-12 · Costos pendientes: proyectos ya gestionados en la lista

- La lista sale tal cual de `APP_PCCTrackingCostosPendientesAprobar`, sin filtro en la app ni en la API. El arquitecto ajustó el procedimiento en la base. Ni la app ni la API cambian.

### 2026-11-12 · Costos pendientes: las cards se ven detrás del buscador al hacer scroll

- **Causa:** las cards pintan su fondo con `Ink`, que dibuja en el `Material` más cercano. Ese es el del bottom sheet, que queda fuera del recorte del `ListView`, y por eso al hacer scroll el fondo de las cards aparece detrás del título y del buscador.
- **Cambio:** cada card lleva un `Material` transparente propio dentro del scroll. El diff es de 6 líneas en `pending_approvals_modal.dart` (commit en `fix/PCC-TRK-001`).
- **Evidencia:** `test/presentation/pcc/tracking/pending_approvals_modal_test.dart` estaba en rojo antes del cambio (el `Material` de la card quedaba fuera del `ListView`) y quedó en verde. El total de tests de tracking es 7/7.
