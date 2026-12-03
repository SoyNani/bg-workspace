# Plan · AQ-017 · App QUAC v2: certificados y paz y salvo por comercio

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/AQ-017-certificados-paz-y-salvo.html` · **Aprobado:** 2026-11-26
> **Linaje:** `feature/AQ-017-certificados` nace de `develop` (`be2e418`) en `quac/app-quac-v2`. Tren: —.
> **Repos:** `quac/app-quac-v2` · **Depende de:** proxy de api-quac-v2 `/v2/crmbaguer/CertificadosCartera` (ya existe; las pruebas usan fakes)
> **Reparto:** una persona

## Restricciones

- **AQ-007.6 no se toca (D8):** `lib/features/paz_y_salvo/**`, la clave `paz_y_salvo` de `CatalogoPantallas.rutas`, `Routes.masPazYSalvo`, la condición `sin_deuda` (`lib/features/mas/domain/condiciones_menu.dart`) y `POST /v2/paz-y-salvo` quedan iguales. Sus tests (`test/features/paz_y_salvo/**`, `test/features/mas/**`) pasan sin editarlos.
- **Token CRM fuera del repo:** variable nueva `TOKEN_CRM_BAGUER` → `Env.tokenCrmBaguer` (`lib/core/env/env.dart`, `defaultValue: ''`) y entrada vacía `"TOKEN_CRM_BAGUER": ""` en `env.example.json`. El valor real va solo en `env.json` (gitignored). Ningún test, fake, comentario ni doc lleva el valor.
- **Un 401 de este servicio no cierra la sesión (D4, decisión del arquitecto):** el feature tiene su **cliente HTTP propio** (`certificadosDioProvider`): misma `baseUrl` (`Env.apiBaseUrl`) y timeouts que `dioProvider`, headers `TokenCrmBaguer: Env.tokenCrmBaguer` y `Accept: application/json`, interceptores `TraceIdInterceptor`, `appVersionInterceptorProvider`, `LoggingInterceptor` y `RetryInterceptor`, **sin** `AuthTokenInterceptor` (no maneja el 401). Desde T5 (D11) envía el Bearer de sesión con un interceptor propio que solo lo adjunta; las rutas ya no llevan `{nit}` y el feature no lee el documento de sesión. `dioProvider`, `AuthTokenInterceptor` y el resto de peticiones de la app no cambian.
- `LoggingInterceptor` (`lib/core/api/interceptors/logging_interceptor.dart`) hoy redacta solo `Authorization` y `TokenAPP`: también debe redactar `TokenCrmBaguer`.
- **La app no inventa valores ni supone reglas:** pinta `nombre`, `numero`, `comercio`, `valorCupo`, `saldo`, `estadoCartera`, `estadoCupo`, `fechaCesion`, `emailEnmascarado` y `mensaje` tal como llegan; no traduce estados, no interpreta `tipoDocumento`, `documento`, `puedeSolicitarPazYSalvo` ni `cancelacionPendiente` para decidir nada (D6). Único texto fijo del lado de la app: los literales del PDF que la spec cita (criterios 6, 8, 10, 11).
- **Criterio 11 (aviso POR CUOTAS con cupo activo y sin saldo) no se implementa sin el dato de spec §8 punto 7:** va en la Task 4, bloqueada.
- **Excluido y tampoco se hace:** cancelación de cupo (`PreguntasCancelacion`, `CancelacionCupo`), historial (`Solicitudes`), ver o descargar el documento, elegir el tipo de documento, cambios en api-quac-v2, CRM o get-web (el ítem del menú va como OPS-AQ-017-3).
- **Sin codegen (ADR-014):** DTOs con `fromJson` manual, estados con `sealed class` + `switch`, `Notifier`/`AsyncNotifier` manuales. Estructura feature-first de `docs/convenciones.md` §1–§6.
- **Frontera de sesión** (`docs/arquitectura.md` §Datos por usuario): los providers que cargan datos hacen `ref.watch(sesionEpocaProvider)`; la solicitud en vuelo usa `ref.listen(sesionEpocaProvider)` + contador de generación, como `PazYSalvoNotifier`. Todo provider no autoDispose con datos del cliente se suma a `invalidarDatosDeUsuario`.
- El `nit` sale de `SecureStorageService.getDocumento()` (`lib/core/auth/secure_storage_service.dart`), solo dígitos; si falta o no es numérico, la app no llama al servicio y muestra el estado de error.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En el menú Más aparece la opción «Certificados y paz y salvo» y abre la lista de comercios del cliente.» | T1 |
| «La lista muestra cada comercio solo con su ícono, sobre un fondo circular de tono claro, y su nombre.» | T1 |
| «Al tocar un comercio se ven sus obligaciones con los datos del servicio y el botón «Solicitar certificado».» | T2 |
| «Al solicitar, el cliente ve la confirmación con el correo enmascarado y el plazo de 48 horas.» | T3 |
| «Si el servicio rechaza la solicitud (por ejemplo, porque ya hay una en curso), el cliente ve el mensaje que devuelve el servicio y el botón sigue activo.» | T3 |
| «Si la solicitud falla por el servicio, el cliente ve la línea de atención de ese comercio; si es POR CUOTAS con cupo activo y sin saldo, ve el aviso para pedir la cancelación a servicio al cliente.» | T3 (línea de atención), T4 (aviso POR CUOTAS) |
| «Carga, lista vacía, error de conexión y falla del servicio tienen su propia pantalla, con opción de reintentar donde aplica.» | T1 (lista), T2 (detalle), T3 (solicitud) |
| «La pantalla de paz y salvo de AQ-007.6 sigue funcionando sin cambios.» | T1, T2, T3 (regresión en la verificación de cada una) |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | `fvm flutter test test/features/certificados/ test/features/mas/ test/features/paz_y_salvo/ test/core/` en verde; un 401 del servicio no lleva a login |
| 2 | T2 | — | tests de detalle en verde; tocar un comercio abre sus obligaciones |
| 3 | T3 | — | tests de solicitud en verde, incluida la frontera de sesión con la solicitud en vuelo |
| 4 | T4 | — (bloqueada por dato de backend, spec §8 punto 7) | test del aviso con el dato confirmado |
| 5 | T5 | — (contrato nuevo del proxy, 2026-11-27) | tests de certificados y core en verde; lista visible en pruebas |

T2 y T3 no se paralelizan: T3 vive en la pantalla de detalle que crea T2.

---

### Task 1: Opción del menú y lista de comercios
**Repo:** quac/app-quac-v2
**Bloqueada por:** ninguna
**Ejecutor:** opus · toca el manejo del 401 de sesión, el token del CRM y la frontera de sesión
**Qué entrega:** Con la clave nueva publicada en el menú Más, el cliente toca «Certificados y paz y salvo» y ve la lista de comercios que devuelve el servicio, cada uno con su ícono en círculo lavanda y su nombre. Ve el esqueleto mientras carga, el estado «sin historial» si la lista llega vacía y el estado de error con «Reintentar» si no hay conexión o el servicio falla; un 401 del servicio muestra el error sin cerrar la sesión.
**Files:**
- Modify: `lib/core/env/env.dart` — `Env.tokenCrmBaguer` (`TOKEN_CRM_BAGUER`, default vacío).
- Modify: `env.example.json` — `"TOKEN_CRM_BAGUER": ""`.
- Create: `lib/features/certificados/data/certificados_dio.dart` — `certificadosDioProvider`, el Dio propio del feature descrito en Restricciones.
- Modify: `lib/core/api/interceptors/logging_interceptor.dart` — redactar `TokenCrmBaguer`.
- Create: `lib/features/certificados/data/certificados_api.dart` — clase `CertificadosApi(Dio)` con `Future<List<ComercioCertificado>> comercios(String nit)` y `certificadosApiProvider` sobre `certificadosDioProvider`; `_mapDio` único para los tres servicios (T2 y T3 agregan sus métodos aquí).
- Create: `lib/features/certificados/data/certificados_dtos.dart` — `ComercioCertificado{empresa: int, codigo: String?, nombre: String}` con `fromJson` manual.
- Create: `lib/features/certificados/data/certificados_exceptions.dart` — `CertificadosApiException` con el tipo de falla: `rechazo` (400, con `mensaje` del servicio), `noAutorizado` (401), `noEncontrado` (404), `servicio` (502 u otro ≥ 500), `red` (sin conexión/timeout), `formato` (cuerpo inesperado).
- Create: `lib/features/certificados/domain/certificados_providers.dart` — provider de la lista (async, `ref.watch(sesionEpocaProvider)`, lee el `nit` de `secureStorageProvider`); estados de lista como `sealed` si el `AsyncValue` no alcanza.
- Create: `lib/features/certificados/presentation/screens/certificados_screen.dart` — pantalla de lista fuera del shell: encabezado «Volver» + sobretítulo + título (como `paz_y_salvo_screen.dart`), esqueleto (`menu_esqueleto.dart`), filas en tarjeta de `MenuSeccionCard`, vacío y error con `QuacTarjetaResultado`.
- Create: `lib/features/certificados/presentation/widgets/certificados_widgets.dart` — fila de comercio (ícono en `CircleAvatar` lavanda + nombre, nada más).
- Create: `lib/features/certificados/routing/certificados_routes.dart` — `certificadosRoutes()`.
- Modify: `lib/core/routing/routes.dart` — `Routes.masCertificados = '/mas/certificados'`.
- Modify: `lib/core/routing/app_router.dart` — `...certificadosRoutes(), // AQ-017` junto a `pazYSalvoRoutes()`.
- Modify: `lib/features/mas/domain/catalogo_pantallas.dart` — clave nueva `'certificados_paz_y_salvo': Routes.masCertificados` (la clave `paz_y_salvo` sigue igual).
- Modify: `lib/features/auth/domain/invalidar_datos_usuario.dart` — solo si el provider de la lista no es autoDispose.
- Create: `test/features/certificados/certificados_fakes.dart`, `test/features/certificados/data/certificados_api_test.dart`, `test/features/certificados/domain/certificados_providers_test.dart`, `test/features/certificados/presentation/certificados_screen_test.dart`.
- Create: `test/features/certificados/data/certificados_dio_test.dart` — el Dio del feature lleva `TokenCrmBaguer` y `Accept`, no lleva `Authorization`, y un 401 no limpia el token ni navega a login.
- Modify: `test/features/mas/domain/catalogo_pantallas_test.dart` — caso de la clave nueva; `test/core/api/interceptors/logging_interceptor_test.dart` — redacción del header nuevo.
**Contrato:**
- `GET {Env.apiBaseUrl}/v2/crmbaguer/CertificadosCartera/{nit}/Empresas`, headers `TokenCrmBaguer`, `Accept: application/json` → 200 `{status: "success", data: [{empresa, codigo, nombre}]}`. Ojo: `data` es **lista**; `desempaquetarData` (`lib/core/api/api_response_helper.dart`) solo acepta `Map`, así que el desempaquetado de lista vive en el feature (no se cambia el helper).
- Errores: 400 con cuerpo crudo (a menudo un string JSON, no `{escenario, mensaje}`) → `rechazo` con ese texto; 401 → `noAutorizado`; 404 → `noEncontrado`; 502 `{escenario, mensaje}` → `servicio`; sin respuesta → `red`. `_mapDio` acepta cuerpo `String` o `Map`.
- La lista se pinta en el orden recibido, una fila por elemento, solo `nombre` (si llega vacío se pinta tal cual: spec §8 punto 1). Lista vacía → «sin historial» (tono `negada`). Cualquier falla → error (tono `error`) con «Reintentar», que repite la consulta.
- Clave de catálogo nueva: `certificados_paz_y_salvo` (la que publica get-web en OPS-AQ-017-3, `tipo: native`, sin condición).
**Costura de prueba:** `certificados_api_test.dart` con Dio real y adaptador fake: ruta con el `nit`, headers, desempaquetado de lista, mapeo 400 (string y map)/401/404/502/red. `certificados_dio_test.dart`: headers del Dio propio, sin `Authorization`, y 401 sin efecto en la sesión. `certificados_screen_test.dart` con `ProviderScope(overrides)` y API mock: carga, dos filas «BAGUER» y «POR CUOTAS» sin otro dato (criterio 2), vacío (3), error + «Reintentar» repite la consulta (4), 401 → error sin pérdida de sesión (12).
**Verificación:** `fvm flutter test test/features/certificados/ test/features/mas/ test/features/paz_y_salvo/ test/core/` en verde; `fvm flutter analyze` y `fvm dart run custom_lint` sin hallazgos nuevos; `git diff develop -- lib/features/paz_y_salvo lib/core/auth lib/core/api/api_client.dart` vacío; `git grep -n TOKEN_CRM_BAGUER` solo muestra `env.dart` y `env.example.json` con valor vacío. Manual con `fvm flutter run --dart-define-from-file=env.json` contra pruebas y el ítem en el menú de pruebas: se ve la lista.
- [x] Hecha · evidencia: commit `e8aed8c`; 382 tests de la verificación en verde y `analyze`/`format` limpios, re-ejecutados por la sesión; suite completa 1601 (línea base 1571) y `custom_lint` sin hallazgos según el ejecutor; diff de `paz_y_salvo`, `core/auth` y `api_client.dart` vacío; `TOKEN_CRM_BAGUER` solo en `env.dart` y `env.example.json`. Mutación: con `AuthTokenInterceptor` en el Dio propio fallan los tests de «sin Authorization» y de «401 no toca la sesión». Revisión: sin P0/P1. P2 anotados: esqueleto de 3 secciones vs 1 del mockup; error único «Revisa tu conexión» para toda falla (es el texto del mockup); `SesionCerradaException` puede pintar el error un instante antes del login; header vacío si falta el token, sin aviso; `DocumentoInvalidoException` en `domain/` y no en `data/`; código duplicado con `paz_y_salvo_screen` (no se puede tocar); falta documentar `TOKEN_CRM_BAGUER` en `AGENTS.md` y el README. **Pendiente R6:** captura en dispositivo y prueba contra el ambiente de pruebas (no hay `env.json` con el token).

### Task 2: Detalle del comercio con sus obligaciones
**Repo:** quac/app-quac-v2
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla y DTO sobre el cliente ya hecho
**Qué entrega:** Al tocar un comercio, el cliente ve sus obligaciones con número, comercio, valor del cupo, saldo, estado de cartera y estado del cupo tal como los devuelve el servicio, la marca «Transferida a TUAVAL S.A.S.» en las cedidas y el botón «Solicitar certificado». Mientras carga ve el esqueleto y, si el servicio falla, el estado de error con «Reintentar».
**Files:**
- Modify: `lib/features/certificados/data/certificados_api.dart` — `Future<DetalleComercio> detalle(String nit, int empresa)`.
- Modify: `lib/features/certificados/data/certificados_dtos.dart` — `DetalleComercio{nombreEmpresa, obligaciones}` y `ObligacionCertificado{numero, comercio, valorCupo, saldo, estadoCartera, estadoCupo, cedidaATuAval, fechaCesion}`; los campos sin formato confirmado (spec §8 punto 3) se guardan como llegan. `tipoDocumento`, `documento`, `puedeSolicitarPazYSalvo`, `cancelacionPendiente` no se usan para decidir nada.
- Modify: `lib/features/certificados/domain/certificados_providers.dart` — provider del detalle por `empresa` (family, `ref.watch(sesionEpocaProvider)`).
- Create: `lib/features/certificados/presentation/screens/detalle_comercio_screen.dart` — esqueleto, tarjetas de obligación (filas tipo `_FilaDesglose` de `scr_029_detalle_cartera_sheet.dart`), explicación y «Te llega por correo» con textos del mockup, botón «Solicitar certificado» (en esta task, sin acción de envío: la conecta T3), error con «Reintentar» y sin línea de atención (la línea solo va al fallar la solicitud, T3).
- Modify: `lib/features/certificados/presentation/widgets/certificados_widgets.dart` — tarjeta de obligación y marca de cesión.
- Modify: `lib/features/certificados/routing/certificados_routes.dart` y `lib/core/routing/routes.dart` — `Routes.masCertificadosDetalle = '/mas/certificados/:empresa'`; el `nombre` del comercio viaja por `extra` y, si falta, se usa `nombreEmpresa` de la respuesta.
- Modify: `lib/features/certificados/presentation/screens/certificados_screen.dart` — tocar una fila navega al detalle.
- Create: `test/features/certificados/presentation/detalle_comercio_screen_test.dart`; Modify: `certificados_api_test.dart`, `certificados_providers_test.dart`, `certificados_fakes.dart`.
**Contrato:** `GET /v2/crmbaguer/CertificadosCartera/{nit}/{empresa}` → 200 `{status, data: {nombreEmpresa, tipoDocumento, documento, puedeSolicitarPazYSalvo, cancelacionPendiente, obligaciones: [...]}}`; errores con el mismo `_mapDio` de T1 (un 400 en el detalle muestra el texto del servicio en el estado de error si llega como texto no vacío; spec §8 punto 4). Cada obligación con `cedidaATuAval == true` muestra el literal «Transferida a TUAVAL S.A.S.» (criterio 6). Montos: formato de moneda existente en el repo; textos de estado sin traducir.
**Costura de prueba:** `detalle_comercio_screen_test.dart` con API mock: consulta con el `empresa` del comercio tocado, una tarjeta por obligación con los seis datos tal cual (criterio 5), marca de cesión (6), botón «Solicitar certificado» visible, error + «Reintentar» repite la consulta. `certificados_api_test.dart`: ruta y parseo del detalle.
**Verificación:** `fvm flutter test test/features/certificados/ test/features/paz_y_salvo/` en verde; `git diff develop -- lib/features/paz_y_salvo` vacío. Manual: en pruebas, tocar BAGUER muestra sus obligaciones.
- [x] Hecha · evidencia: commit `55740ed`; 420 tests (certificados, mas, paz_y_salvo, core) en verde y `analyze`/`format` limpios, re-ejecutados por la sesión; diff de `paz_y_salvo` y `core/auth` vacío. Revisión: 3 P1 corregidos con test primero (ruta por constante `Routes.certificadoDetalle`; montos guardados como texto, con número formateado sin perder decimales y texto no numérico pintado tal cual; `obligaciones` ausente o null tratada como lista vacía, sin encabezado ni tarjetas). P2 anotados: botón deshabilitado hasta T3; `cedidaATuAval` ausente cuenta como false; fuentes y colores en línea como en `paz_y_salvo`; `_FilaDato` duplica `_FilaDesglose` de cartera; `_contenido` es un método estático y no un widget. **Pendiente R6:** dispositivo y ambiente de pruebas.

### Task 3: Solicitar certificado: confirmación, aviso de rechazo y falla con línea de atención
**Repo:** quac/app-quac-v2
**Bloqueada por:** T2
**Ejecutor:** opus · envío único, operación en vuelo con frontera de sesión y mapeo de errores con casos borde
**Qué entrega:** En el detalle, «Solicitar certificado» pasa a «Enviando solicitud», no se puede tocar dos veces y envía una sola solicitud para ese comercio. Si el servicio la recibe, el cliente ve la confirmación con el correo enmascarado y el plazo de 48 horas; si la rechaza (400), ve el texto del servicio como aviso y el botón sigue activo; si falla (502, 401 o sin conexión), ve el estado de falla con «Reintentar» y la línea de atención de ese comercio, sin perder la sesión.
**Files:**
- Modify: `lib/features/certificados/data/certificados_api.dart` — `Future<ResultadoSolicitudCertificado> solicitar(String nit, int empresa)`, sin cuerpo.
- Modify: `lib/features/certificados/data/certificados_dtos.dart` — `ResultadoSolicitudCertificado{emailEnmascarado, mensaje?}`; el resto de campos, incluido `documento`, no se usa ni se muestra.
- Modify: `lib/features/certificados/domain/certificados_providers.dart` — `sealed` del estado de solicitud (inicio, enviando, recibida, rechazada(mensaje), falla) y su `Notifier` por `empresa` (family autoDispose) con envío único, `keepAlive` en vuelo y `ref.listen(sesionEpocaProvider)` + generación, como `PazYSalvoNotifier`.
- Create: `lib/features/certificados/domain/linea_atencion.dart` — tabla de líneas de atención del PDF (R21) por `nombre` del comercio: BAGUER «01 8000 423550 / 300 921 9501», POR CUOTAS «(607) 7000 225», TUAVAL «(607) 700 0228»; nombre sin entrada → no se muestra línea (no se inventa; spec §8 punto 8).
- Modify: `lib/features/certificados/presentation/screens/detalle_comercio_screen.dart` — botón conectado, `PopScope` que bloquea volver en vuelo, aviso en línea del 400 (colores del tono `enCurso`), confirmación y falla con `QuacTarjetaResultado`.
- Modify: `lib/features/certificados/presentation/widgets/certificados_widgets.dart` — aviso en línea y bloque de línea de atención.
- Create: `test/features/certificados/domain/solicitud_certificado_sesion_test.dart` (frontera de sesión con la solicitud en vuelo, referencia `test/features/cupo/domain/aumento_cupo_sesion_test.dart`); Modify: `certificados_api_test.dart`, `certificados_providers_test.dart`, `detalle_comercio_screen_test.dart`.
- Create: `docs/iteraciones/aq-017-certificados.md` y `lib/features/certificados/README.md`; Modify: `docs/iteraciones/README.md` — doc de cierre e índice (T4 los actualiza si se desbloquea).
**Contrato:** `POST /v2/crmbaguer/CertificadosCartera/{nit}/{empresa}/Solicitar` sin cuerpo → 200 `{status, data: {idSolicitud, numeroSolicitud, estado, estadoDescripcion, enviado, emailEnmascarado, mensaje}}`. Confirmación: `emailEnmascarado` y plazo de 48 horas, sin mostrar `documento`; si `mensaje` llega no vacío se muestra ese texto, si no, el literal «recibirá el documento en su correo dentro del tiempo las siguientes 48 horas» (criterio 8). 400 → aviso con el texto del servicio, el botón vuelve a «Solicitar certificado» activo (criterio 9, D10); no se distingue «en curso» de otros 400 (spec §8 punto 6). 502, 401, 404, `red` o `formato` → falla con «Reintentar» y línea de atención (criterios 10 y 12). El POST no se reintenta solo salvo `connectionTimeout` (regla vigente de `RetryInterceptor`).
**Costura de prueba:** `detalle_comercio_screen_test.dart` con API mock: «Enviando solicitud» y un solo llamado ante doble toque (criterio 7), confirmación con `j***@correo.com` con y sin `mensaje` (8), 400 → aviso y botón activo (9), 502 y sin conexión → falla con la línea de BAGUER y de POR CUOTAS (10), 401 → falla y la sesión sigue (12). `solicitud_certificado_sesion_test.dart`: cambio de época con la solicitud en vuelo no publica el resultado al usuario siguiente.
**Verificación:** `fvm flutter test` completo en verde; `fvm flutter analyze` y `fvm dart run custom_lint` sin hallazgos nuevos; `git diff develop -- lib/features/paz_y_salvo test/features/paz_y_salvo` vacío (criterio 13). Manual en pruebas: solicitar en BAGUER muestra la confirmación con el correo enmascarado; solicitar otra vez muestra el aviso del servicio.
- [x] Hecha · evidencia: commit `bee61af`; 469 tests (certificados, mas, paz_y_salvo, core) en verde y `analyze`/`format` limpios, re-ejecutados por la sesión; diff de `paz_y_salvo` y `core/auth` vacío. Mutación: sin el chequeo de generación fallan los tests de frontera de sesión; sin la guarda de envío único fallan los de provider y pantalla. Revisión: 2 P1 corregidos con test primero (se vuelve a comprobar la generación después de leer el documento, para no enviar el NIT de otro usuario; aviso «No puedes salir mientras se envía» del mockup) y 1 P2 (correo sin repetir en la confirmación). Desvíos aprobados: el aviso del 400 muestra solo el texto del servicio (el mockup se alineó); el literal de 48 h va como en el mockup; los teléfonos usan «/», como en el PDF. P2 anotados: un 400 sin texto se trata como falla; `AvisoRechazoSolicitud` duplica el tono `enCurso`; la línea de atención usa el `titulo` de la pantalla. **Pendiente R6:** dispositivo y ambiente de pruebas.

### Task 4: Aviso de cancelación de cupo para POR CUOTAS con cupo activo y sin saldo
**Repo:** quac/app-quac-v2
**Bloqueada por:** T3 y el dato de backend de spec §8 punto 7 (qué campo identifica POR CUOTAS con cupo activo y sin saldo)
**Ejecutor:** sonnet · aviso en pantalla condicionado por un dato que backend define
**Qué entrega:** Cuando el servicio indica que el cliente de POR CUOTAS tiene cupo activo y sin saldo, al solicitar ve, además de la confirmación, el aviso de que la cancelación del cupo y el paz y salvo se piden a servicio al cliente de POR CUOTAS: (607) 7000 225, contacto@quac.com.co.
**Files:**
- Modify: `lib/features/certificados/data/certificados_dtos.dart` — el campo que confirme backend (en el detalle o en la respuesta de `Solicitar`, según lo que digan).
- Modify: `lib/features/certificados/domain/certificados_providers.dart` — el estado «recibida» lleva si aplica el aviso.
- Modify: `lib/features/certificados/presentation/screens/detalle_comercio_screen.dart` y `.../widgets/certificados_widgets.dart` — aviso debajo de la confirmación (colores del tono `enCurso`, estado `s-cupo` del mockup).
- Modify: `test/features/certificados/presentation/detalle_comercio_screen_test.dart`, `certificados_fakes.dart`; `docs/iteraciones/aq-017-certificados.md`.
**Contrato:** el aviso aparece solo cuando el dato confirmado por backend lo indica; nunca se deduce de `nombre`, `saldo`, `estadoCupo` ni `cancelacionPendiente` sin esa confirmación. Textos literales del criterio 11. No se consumen `PreguntasCancelacion` ni `CancelacionCupo` (D7).
**Costura de prueba:** `detalle_comercio_screen_test.dart`: con el dato en verdadero se ven confirmación y aviso; con el dato en falso o ausente, solo la confirmación.
**Verificación:** `fvm flutter test test/features/certificados/` en verde. Si el dato no llega antes del merge, la task queda abierta y el criterio 11 pasa a riesgo residual del QA.
- [ ] Hecha · evidencia:

### Task 5: Contrato nuevo del proxy: el NIT sale del Bearer de sesión
**Repo:** quac/app-quac-v2
**Bloqueada por:** T3 (cambia el cliente y los tres servicios ya hechos)
**Ejecutor:** opus · toca el header de sesión, el manejo del 401 y la frontera de sesión
**Origen:** 2026-11-27, prueba en dispositivo contra pruebas: `GET …/CertificadosCartera/{nit}/Empresas` responde 404 «route could not be found». La arquitecta confirmó en Postman que backend cambió el contrato: el NIT ya no va en la ruta, lo toma del token de sesión, y las rutas exigen `Authorization: Bearer <token de sesión>` + `TokenCrmBaguer`. Sondeo sin credenciales del 2026-11-27: `GET Empresas`, `GET {empresa}` y `POST {empresa}/Solicitar` → 401 (existen); `GET {nit}/{empresa}` → 404.
**Qué entrega:** La lista de comercios, el detalle y la solicitud funcionan contra el ambiente de pruebas: la app llama las rutas sin NIT, con el Bearer de la sesión y el token estático, y un 401 sigue mostrando el error de la pantalla sin cerrar la sesión.
**Files:**
- Modify: `lib/features/certificados/data/certificados_dio.dart` — interceptor propio del feature que adjunta `Authorization: Bearer <access_token>` leído de `secureStorageProvider` en cada request (si no hay token, no se adjunta). **No** usa `AuthTokenInterceptor` ni maneja el 401.
- Modify: `lib/features/certificados/data/certificados_api.dart` — `comercios()`, `detalle(int empresa)`, `solicitar(int empresa)` sin `nit`.
- Modify: `lib/features/certificados/domain/certificados_providers.dart` — ya no lee el documento de sesión (se quita `_nitEnSesion` y la excepción de documento inválido si queda sin uso). Se conservan `ref.watch(sesionEpocaProvider)`, el envío único y el chequeo de generación justo antes de enviar.
- Modify: tests de `test/features/certificados/**` y `lib/features/certificados/README.md`, `docs/iteraciones/aq-017-certificados.md`.
**Contrato:** `GET {Env.apiBaseUrl}/v2/crmbaguer/CertificadosCartera/Empresas`, `GET …/{empresa}`, `POST …/{empresa}/Solicitar` (sin cuerpo). Headers: `TokenCrmBaguer`, `Accept: application/json`, `Authorization: Bearer <token de sesión>`; sin `TokenAPP`. Respuestas y mapeo de errores iguales a T1–T3.
**Costura de prueba:** `certificados_dio_test.dart`: lleva `Authorization: Bearer <token>` cuando hay token guardado y no lo lleva cuando no hay; un 401 no limpia el token ni navega a login. `certificados_api_test.dart`: las tres rutas sin NIT. Tests de providers y de frontera de sesión siguen verdes sin leer el documento.
**Verificación:** `fvm flutter test test/features/certificados/ test/features/mas/ test/features/paz_y_salvo/ test/core/` en verde; `analyze`, `custom_lint` y `format` limpios; `git diff develop -- lib/features/paz_y_salvo lib/core/auth lib/core/api/api_client.dart` vacío. Manual: en pruebas se ve la lista de comercios.
- [x] Hecha · evidencia: commit `d2328e7` (push pendiente: las credenciales de GitHub de esta máquina perdieron acceso a `Digital-Baguer/app-quac-v2`); 464 tests de la verificación en verde, `analyze` y `format` limpios, re-ejecutados por la sesión; `custom_lint` limpio según el ejecutor; diff protegido vacío. Mutación: sin el chequeo de generación falla el test de frontera de sesión. Revisión: sin P0/P1. P2 anotados: si leer el token lanza dentro del interceptor, Dio lo entrega como falla de red; el Bearer se lee dos veces (en `exigirSesion` y en el interceptor), así que la frase «el POST no sale con el Bearer del usuario siguiente» ya no es exacta, aunque el peor caso es un 401; el interceptor copia el `onRequest` de `AuthTokenInterceptor`; el test de frontera usa un Dio sin interceptores; falta un caso de 401 con `escenario: 1502`; nombres de tests que describen la firma. **Riesgo para QA:** un 401 por sesión revocada (`hash_cel`) en esta pantalla se muestra como falla y no cierra la sesión (criterio 12); la siguiente pantalla de la app sí la cierra. **Pendiente R6:** ver la lista en dispositivo contra pruebas.

**Ajuste de la arquitecta (2026-11-27, sobre T2/T3):** en el detalle, la explicación «El sistema elige el documento…» y la tarjeta «Te llega por correo» se reemplazan por un solo mensaje: «Según tu situación con el comercio, te enviamos el documento que corresponde a tu correo registrado, en máximo 48 horas.». El mensaje y el botón (y el aviso del 400, si lo hay) van en un pie fijo al final de la pantalla, fuera de la lista que se desplaza. Mockup alineado. Test: `detalle_comercio_screen_test.dart` comprueba el texto único y que mensaje y botón no están dentro del `Scrollable` y quedan al borde inferior; 110 tests de certificados en verde, `analyze` limpio.

**Ajuste de la arquitecta (2026-11-30, sobre T2/T3 y adelanto parcial de T4):**
- La lista de comercios va sin el título «TUS COMERCIOS».
- En la confirmación de la solicitud de POR CUOTAS va el bloque «¿Necesitas el paz y salvo?» de la presentación (`ecommerce-workspace/docs/mockups/AQ-017-presentacion.html`, vista «enviada»). Va dentro de la tarjeta, antes de «Entendido».
- El enlace «Solicitar paz y salvo» abre la ruta nueva `/mas/certificados/:empresa/paz-y-salvo` (`PazYSalvoPorCuotasScreen`). Por ahora la vista tiene solo el encabezado; el contenido lo define la arquitecta.
- Por decisión de la arquitecta, el bloque sale según el **nombre** del comercio (`esPorCuotas`), en toda confirmación de POR CUOTAS. Esto se aparta del contrato de T4, que pide el dato de backend de spec §8 punto 7. T4 sigue abierta para condicionar el bloque a ese dato.
- Mockup alineado (pestaña `s-cupo`).
- Tests: el bloque sale solo en POR CUOTAS y antes de «Entendido»; navegación de ida y vuelta; la ruta. En verde: 207 tests de certificados y mas, 222 de core. `analyze` limpio.

**Contrato nuevo de la arquitecta (2026-11-30): «Antes de cancelar tu cupo».**
- Servicio: `GET /v2/crmbaguer/CertificadosCartera/{empresa}/AntesDeCancelar`, mismo cliente y headers que el resto del feature.
- Respuesta 200: `{status, data: {titulo, descripcion, items: [texto]}}`.
- `PazYSalvoPorCuotasScreen` lo consume con `antesDeCancelarProvider` (autoDispose, época de sesión, `exigirSesion`). Muestra el título, la descripción (tarjeta con ícono de alerta) y los ítems con check, todo tal como llega y en texto oscuro.
- Mientras carga, esqueleto. Un 400 con texto muestra ese texto; cualquier otra falla, el genérico. «Reintentar» vuelve a consultar.
- Los botones «Continuar» y «Conservar mi cupo» de la presentación quedan por definir.
- Tests: `certificados_antes_de_cancelar_api_test.dart` y `paz_y_salvo_por_cuotas_screen_test.dart`. 133 tests de certificados en verde y `analyze` limpio.

**Decisión de la arquitecta (2026-11-30): preguntas y PQR de la cancelación del cupo.** Cambia D7 en lo que toca a `PreguntasCancelacion`: ahora sí se consume. `CancelacionCupo` sigue sin usarse; la solicitud se radica como PQR.
- «Continuar» (pie fijo de «Antes de cancelar tu cupo») abre `/mas/certificados/:empresa/paz-y-salvo/preguntas` (`PreguntasCancelacionScreen`, «Cuéntanos por qué»).
- Preguntas: `GET /v2/crmbaguer/CertificadosCartera/PreguntasCancelacion`, sin comercio ni NIT en la ruta (se supone igual al contrato T5; confirmar en pruebas). Se ordenan por `orden`.
  - Con `opciones`: selección única.
  - Sin opciones: texto libre de máximo 2.000 caracteres.
  - `tipo` no decide nada, porque sus valores no están documentados.
- «Enviar solicitud» se activa cuando las preguntas obligatorias tienen respuesta. Radica `POST /v2/pqr` (`local_docs/AQ-017/Documentacion servicio registrar PQR.md`) por `dioProvider`, con `TokenAPP` y el Bearer de la sesión; aquí un 401 sigue la regla general de la sesión.
- `descripcion`: «Solicitud de cancelación de cupo para paz y salvo de POR CUOTAS.» y luego una línea «pregunta: respuesta» por cada pregunta respondida (opción elegida por la arquitecta).
- Éxito: «Recibimos tu solicitud» con `n_ticket`, como la vista «pqr» de la presentación. «Entendido» vuelve a la lista de comercios.
- Fallas: aviso sobre el botón, que sigue activo, y las respuestas se conservan.
  - 429: límite de una hora.
  - 422 y 502: su `mensaje`.
  - El resto: genérico.
- Mientras se envía, el back queda bloqueado.
- ~~Pendiente de backend: `nit_comercio` de POR CUOTAS.~~ Resuelto el 2026-12-01: `Empresas` ahora trae `nitEmpresa` por comercio (número). `ComercioCertificado.nitEmpresa` lo guarda como solo dígitos (`null` si no llega o no es entero positivo). `nitComercioProvider(empresa)` lo toma de la lista de comercios, que sigue viva en la pila de pantallas, así que no hace otra consulta. Si el comercio no trae NIT, la radicación muestra «Aún no podemos radicar tu solicitud…» sin llamar al servicio.
- **2026-12-03, pendiente de backend: bloqueo de una segunda solicitud de cancelación de cupo.** Requerimiento entregado a backend en `requerimiento-backend-bloqueo-pqr-cancelacion.md`.
  - La validación va en dos puntos: `AntesDeCancelar` devuelve `solicitudVigente` (200, es un estado) y `/v2/pqr` responde 409 con `mensaje`, `numero` y `fecha`.
  - Backend define la regla (vigencia y cómo identificar la PQR); la app solo muestra el mensaje, el número y la fecha, con «Entendido» hacia la lista de comercios.
  - Sin código hasta que backend confirme el contrato (preguntas de §8 del requerimiento). Será la task T6.
- **Revertido el mismo 2026-12-01 por decisión de la arquitecta: la solicitud vuelve a `POST /v2/pqr`** (documento «Documentacion servicio registrar PQR.md»), con `nit_comercio` tomado de `nitEmpresa` y la `descripcion` armada.
  - En pruebas `/v2/pqr` sigue respondiendo 404: falla hasta que backend publique la ruta.
  - Se conserva el ajuste de errores: un 409 de los servicios del CRM se trata como el 400 y muestra su texto. Por ejemplo, `CancelacionCupo` respondía «El cliente no cumple las condiciones…».
  - El bloque de abajo queda como historia del intento.
- ~~Cambio del 2026-12-01: la solicitud va a `CancelacionCupo`, no a `/v2/pqr`.~~
  - En pruebas, `POST /v2/pqr` responde 404 «The route api/v2/pqr could not be found». `POST /v2/crmbaguer/CertificadosCartera/CancelacionCupo` sí existe: sin credenciales responde 401. Es el servicio 5 de «Documentacion servicios apibaguer.md», sin NIT en la ruta porque lo toma del Bearer (T5).
  - Cuerpo: `{respuestas: [{idPregunta, respuesta}]}`, una por pregunta respondida, sin espacios en los extremos; no se envía `notas`. El CRM radica la PQR y devuelve `numeroPqr`.
  - Confirmación: «Radicamos tu solicitud con el número {numeroPqr}», o `numeroSolicitud` si no llega; sin número, el mismo texto sin él.
  - Fallas: un 400 con texto muestra ese texto; lo demás, el genérico.
  - Se quitaron `PqrApi`, la `descripcion` armada y el uso de `nitEmpresa` para la PQR (el campo queda en el DTO de comercios, sin uso). D7 cambia otra vez: ahora sí se consume `CancelacionCupo`.
- «Conservar mi cupo» (2026-12-01): botón de texto debajo de «Continuar», en el mismo pie fijo. No llama a ningún servicio. Muestra «Conservas tu cupo» («No cancelamos nada. Tu cupo con Por Cuotas sigue activo y tu estado de cuenta llega a tu correo.»), con el tono nuevo `neutro` de `QuacTarjetaResultado` (candado sobre lavanda), y «Entendido» vuelve a la lista de comercios. Es la vista «conserva» de la presentación.
- Tests: `cancelacion_cupo_api_test.dart`, `cancelacion_cupo_test.dart` y `preguntas_cancelacion_screen_test.dart`. En verde: 538 tests (certificados, paz_y_salvo, cupo, shared, core). `analyze` limpio.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-AQ-017-1 | Poner el valor de `TOKEN_CRM_BAGUER` de cada ambiente en el `env.json` del build, fuera del repo; rotar el de pruebas porque se compartió en un chat | arquitecto | antes |
| OPS-AQ-017-2 | Backend despliega en api-quac-v2 la validación de que el `nit` de la ruta sea el del cliente en sesión (D4) | backend | antes de publicar la app |
| OPS-AQ-017-3 | get-web publica en el menú Más el ítem «Certificados y paz y salvo», `tipo: native`, `destino: certificados_paz_y_salvo`, sin condición | arquitecto / get-web | después de que la versión de la app esté en tiendas |

## Riesgos residuales

- **Por confirmar con backend (spec §8):** la app no supone ninguno.
  1. Que `nombre` del comercio llegue siempre lleno: si llega vacío, la fila queda sin nombre.
  2. Valores posibles de `estadoCartera` y `estadoCupo`: se pintan tal cual.
  3. Formato de `numero`, `comercio` y `fechaCesion`: se pintan tal cual.
  4. Texto del 400 en el detalle (hoy texto plano): se muestra si llega como texto.
  5. Contenido de `mensaje` y `documento` en `Solicitar` y si `mensaje` llega siempre: hay texto de respaldo del PDF para `mensaje`; `documento` no se muestra.
  6. Cómo distinguir «ya hay una solicitud en curso» de otros 400: todos los 400 muestran el texto del servicio.
  7. Qué dato identifica POR CUOTAS con cupo activo y sin saldo: bloquea la Task 4 (criterio 11).
  8. Relación entre el código `empresa` y el comercio del PDF para la línea de atención: el plan la toma por `nombre`; si el nombre no coincide, no se muestra línea.
- **El token estático queda compilado en la APK** y es extraíble (deuda de spec §8, D4); mientras OPS-AQ-017-2 no esté en producción, con ese token se puede consultar o solicitar por cualquier NIT. La app no debe publicarse antes de OPS-AQ-017-2.
- **El cliente propio no envía el Bearer de sesión.** Si backend exige el Bearer para validar el NIT contra la sesión (OPS-AQ-017-2), hay que agregarlo después al `certificadosDioProvider` (solo adjuntarlo, sin tratar el 401 como sesión revocada). → Pasó el 2026-11-27: lo resuelve T5.
- **Demostración manual depende del ítem en el menú:** hasta OPS-AQ-017-3 el ítem no aparece en producción; en pruebas hace falta publicarlo en el get-web de pruebas o verificar con los widget tests.
- **El repo no tiene `AGENTS.md` propio:** recomendar `/doc-contexto quac/app-quac-v2` antes de `/implementar AQ-017`, para que los ejecutores no relean `docs/convenciones.md` y `docs/arquitectura.md` completos en cada task.
