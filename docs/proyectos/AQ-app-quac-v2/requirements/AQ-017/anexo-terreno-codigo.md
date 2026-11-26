# AQ-017 · Terreno en app-quac-v2 (Certificados y paz y salvo)

Repo: `G:/mobileProject/appbaguer-workspace/repos/quac/app-quac-v2` · rama local `develop` @ `be2e418` · solo lectura (solo `git fetch origin`). Fecha: 2026-11-26.

## 0. ACTUALIZACIÓN: el proxy en api-quac-v2 YA EXISTE (sustituye lo dicho en §3, §4 y §6 sobre apibaguer)

Fuente: `local_docs/AQ-017/Documentacion servicios apibaguer.md` (carpeta `local_docs/` está en `.gitignore:83`, no versionada). También hay `local_docs/AQ-017/README.MD` (volcado Scalar de apibaguer) y `local_docs/AQ-017/Paz y Salvos v1 22sep.pdf` (no leído).

- api-quac-v2 expone el tag CertificadosCartera del CRM **tal cual** en `{API_QUAC_V2}/api/v2/crmbaguer/CertificadosCartera` (doc `:3-9, :29-33`). Pruebas: `https://testapi-v2.porcuotas.app` → encaja con `Env.apiBaseUrl` (`https://testapi-v2.porcuotas.app/api`), o sea rutas relativas `/v2/crmbaguer/CertificadosCartera/...` con el Dio actual o uno nuevo con la misma base.
- Servicios (doc `:48-151`):
  1. `GET /{nit}/Empresas` → `[{empresa, codigo, nombre}]` (lista de comercios del cliente; fuente distinta de `HomeData.creditos`).
  2. `GET /{nit}/{empresa}` → evaluación: `puedeSolicitarPazYSalvo`, `tuvoObligaciones`, `cancelacionPendiente`, `obligaciones[]{numero, comercio, valorCupo, saldo, estadoCartera, estadoCupo, cedidaATuAval, fechaCesion}`; puede 400 con mensaje.
  3. `POST /{nit}/{empresa}/Solicitar` sin cuerpo → `{idSolicitud, numeroSolicitud, estado, estadoDescripcion, enviado, emailEnmascarado, mensaje}`; 400 (p. ej. ya existe solicitud); el CRM también declara 404/409 (`README.MD:150-195`).
  4–6. `GET /PreguntasCancelacion`, `POST /{nit}/CancelacionCupo`, `GET /{nit}/Solicitudes` (fuera del alcance de AQ-017 salvo que la spec lo pida).
- Formato (doc `:35-46`): 200 `{status: success, data}`; error de negocio del CRM con su HTTP (400…) y **cuerpo crudo, a menudo un string JSON** `"mensaje"` (no el `{escenario, mensaje}` habitual → `desempaquetarData` sirve para 200, pero el `_mapDio` debe aceptar `String`); 404 `NOT_FOUND` si nit no numérico; 401 `UNAUTHENTICATED`; 502 `{escenario, mensaje}` si el CRM no responde (timeout 10 s).
- **Auth** (doc `:11-27`): header estático `TokenCrmBaguer: <CRM_BAGUER_TOKEN_RUTAS>`; **no** usa `TokenApp` ni Bearer de sesión. El usuario dio el valor de pruebas en el chat; **no lo copio aquí**: va en `env.json` (gitignored) como variable nueva p. ej. `TOKEN_CRM_BAGUER` + `Env.tokenCrmBaguer` + entrada vacía en `env.example.json`. Nunca en el repo.
- **Implicaciones para la app:**
  - El NIT viaja en la ruta → la app debe tomarlo de `SecureStorageService.getDocumento()` (§4). Hay que validar que sea solo dígitos (≤15) o el proxy da 404.
  - **No usar `dioProvider` tal cual**: `AuthTokenInterceptor.onError` trata **cualquier 401** como sesión revocada y saca al usuario a login (`lib/core/auth/auth_token_interceptor.dart:90`). Un `TokenCrmBaguer` mal configurado cerraría la sesión del cliente. Opciones: Dio propio del feature (misma `baseUrl`, header `TokenCrmBaguer`, TraceId/AppVersion/Logging, sin AuthToken) o marcar la petición para que el interceptor ignore su 401.
  - Riesgo de seguridad a escalar (no bloquea la exploración): un token estático compilado en la APK es extraíble, y con él cualquiera puede consultar obligaciones y **solicitar certificados de cualquier NIT** (IDOR); el proxy no liga el NIT a la sesión. Recomendable que api-quac-v2 exija además el Bearer y verifique que `{nit}` = documento del token (o rutas sin nit). Decisión para backend/arquitecto.
  - El token se pegó en claro en el chat; si también vale fuera de pruebas, conviene rotarlo.

## 1. Git

- Tras `git fetch origin`: `git rev-list --left-right --count develop...origin/develop` = `0 0`. **origin/develop NO está delante**; local = remoto = `be2e418 fix(.gitignore): agregando carpeta de local_docs`.
- **Ninguna rama remota de paz y salvo / AQ-007.6 / certificados / AQ-017** (`git branch -r | grep -iE 'paz|007|cert|017'` vacío). `feature/AQ-007.6-paz-y-salvo` ya fue borrada tras el merge.
- Commits que trajeron `lib/features/paz_y_salvo` (más antiguos, `git log --oneline -- lib/features/paz_y_salvo | tail -3`):
  - `f856fc9 feat(AQ-007.6): B2 feature paz_y_salvo: API, estados y envio unico` (el que crea la carpeta)
  - `6a8540b feat(AQ-007.6): B3 pantalla Certificado de paz y salvo y tarjeta de resultado compartida`
  - `3180937 fix(AQ-007.6): B2 el limite por hora de paz y salvo llega como 422/802`
  - Entró a develop vía merge `aaf166e merge: trae feature/AQ-007.6-paz-y-salvo (...)`. Cambios posteriores: `ad61664` (no recarga Home con deuda), `5e2458c` (docs), `6f4690b AQ-031 feat: avisos de error usan el titulo del api`.
- Ramas remotas recientes (committerdate):
  - 2026-11-26 `origin/develop` = be2e418
  - 2026-11-25 `origin/main` ff4c77b «Merge PR #14 from develop» (main y develop difieren solo en ese merge commit: `1 1`)
  - 2026-11-23 `origin/release/4.1.0` (PR #7 AQ-014-icon-niveles)
  - 2026-11-23 `origin/feature/AQ-031-1`, 2026-11-22 `origin/feature/AQ-019`, `origin/fix/AQ-031-app-ventana-autorizado`, 2026-11-19 `origin/feature/AQ-031`, 2026-11-13 `origin/fix/ajustes-salida-v401`
- **Punta del tren mobile = `develop`** (≡ main). `develop...release/4.1.0` = `28 0`, `develop...feature/AQ-031-1` = `24 0`, `develop...feature/AQ-019` = `27 0`: todas están contenidas en develop (release/4.1.0 ya se mergeó: `3c38d38 Merge PR #13 from release/4.1.0`, luego PR #14 develop→main). Todas contienen paz y salvo. AQ-017 debe ramificar de `develop`.

## 2. Feature actual `lib/features/paz_y_salvo` (AQ-007.6)

Archivos (594 LOC):
- `data/paz_y_salvo_api.dart` (74) — `POST /v2/paz-y-salvo` sin body, el documento sale de la sesión (`:24-28`). Escenarios `1300` con deuda / `1301` sin crédito (`:16-17`); `_mapDio` toma 422/502 con `{escenario, mensaje, titulo, data.comercios}` (`:47-69`). Provider con `dioProvider` (`:72-74`).
- `data/paz_y_salvo_dtos.dart` (33) — `ResultadoPazYSalvo{estado: enviada|en_proceso, correo enmascarado}`; estado desconocido → `FormatException` (`:13-26`).
- `data/paz_y_salvo_exceptions.dart` (34) — `PazYSalvoApiException{escenario, mensaje, comercios, titulo}`.
- `domain/paz_y_salvo_providers.dart` (126) — sealed `EstadoPazYSalvo`: Inicio, Enviando, Enviada, EnProceso, ConDeuda(comercios), SinCredito, Falla (`:23-61`). `PazYSalvoNotifier` AutoDispose: envío único, `keepAlive` en vuelo, frontera de sesión con `ref.listen(sesionEpocaProvider)` + contador de generación (`:63-121`).
- `presentation/screens/paz_y_salvo_screen.dart` (218) — encabezado «TU CRÉDITO / Certificado de paz y salvo» (`:46-65`), switch de estados con `QuacTarjetaResultado` (`:67-121`), `PopScope` bloquea back en vuelo (`:30-31`), botón «Solicitar certificado» (`:211-215`).
- `presentation/widgets/paz_y_salvo_widgets.dart` (96) — `IntroPazYSalvo` (`:12`), `CorreoPazYSalvo` (`:56`).
- `routing/paz_y_salvo_routes.dart` (13) — `GoRoute(path: Routes.masPazYSalvo, name: 'masPazYSalvo')` fuera del shell.
- Ruta: `lib/core/routing/routes.dart:121` `masPazYSalvo = '/mas/paz-y-salvo'`; registrada en `lib/core/routing/app_router.dart:369` (`...pazYSalvoRoutes()`), import `:57`.
- Tests: `test/features/paz_y_salvo/{data/paz_y_salvo_api_test.dart, domain/paz_y_salvo_providers_test.dart, presentation/paz_y_salvo_screen_test.dart, paz_y_salvo_fakes.dart}`; además `test/features/mas/` (catálogo, menu_visible, mas_dtos usan la etiqueta «Certificado de paz y salvo»: `test/features/mas/data/mas_dtos_test.dart:32`, `domain/catalogo_pantallas_test.dart:110`, `domain/menu_visible_test.dart:23`).
- Doc de cierre: `docs/iteraciones/aq-007.6-paz-y-salvo.md` (deuda P3-7, P3-8 duplicación `_principal/_volverAlMenu/_irAlMenu` con SCR-056).

Cómo se entra:
- Tab Más server-driven: `GET /v2/mas/menu` (`lib/features/mas/data/mas_api.dart:19`). Ítem `{clave, etiqueta, tipo, destino, condicion}` (`lib/features/mas/data/mas_dtos.dart:5-24`).
- `tipo: native` → `CatalogoPantallas.resolver(item.destino)` (`lib/features/mas/domain/accion_menu.dart:15-17`); clave `'paz_y_salvo': Routes.masPazYSalvo` en `lib/features/mas/domain/catalogo_pantallas.dart:16`. Clave desconocida → `OmitirMenu` (`accion_menu.dart:43-44`).
- Condición `sin_deuda` (`lib/features/mas/domain/condiciones_menu.dart:9-22`): Home `AsyncData` sin `isLoading`, todos `deudaTotal <= 0` y alguno `cupoAprobado > 0`; condición desconocida oculta el ítem.

Reutilizable para AQ-017:
- `QuacTarjetaResultado` (`lib/shared/widgets/quac_tarjeta_resultado.dart`) para resultados por comercio.
- Patrón Notifier con frontera de sesión/generación + `keepAlive` + envío único (ahora por comercio: family o mapa de estados por NIT).
- Encabezado, `IntroPazYSalvo`/`CorreoPazYSalvo`, `PopScope`, estructura de tests/fakes.
- Lista de comercios: ya disponible en `HomeData.creditos` (`Credito.comercioNit`, `comercioAlias`, `cupoAprobado`, `deudaTotal`… `lib/features/home/data/home_dtos.dart:79-141, 310-348`), provider `homeProvider` (`lib/features/home/domain/home_providers.dart:65`). Ojo: son comercios con crédito QUAC; si apibaguer devuelve su propia lista de empresas, decidir fuente única.
- Si el ítem del menú deja de ser solo «sin deuda» (certificados por comercio aplican también con deuda en otros), habrá que revisar/retirar la `condicion: sin_deuda` (es dato de get-web/API, no código).
- Al reemplazar: la ruta y la clave `paz_y_salvo` pueden mantenerse apuntando a la nueva pantalla para no depender de cambio en get-web, o crear clave nueva y retirar la vieja.

## 3. Cliente HTTP

> Nota: lo de abajo se escribió antes de conocer el proxy; la conclusión vigente está en §0 (proxy `/api/v2/crmbaguer/CertificadosCartera` ya existe con `TokenCrmBaguer`).

- Único Dio con interceptores: `dioProvider` en `lib/core/api/api_client.dart:78-105`. `baseUrl: Env.apiBaseUrl` (`:81`), headers `Accept`, `Content-Type`, `TokenAPP: Env.tokenApp` (`:84-88`). Interceptores en orden (`:92-102`): TraceId → `AuthTokenInterceptor` (Bearer del access_token de api-quac-v2 en SecureStorage, 401 → limpia sesión y va a login; `lib/core/auth/auth_token_interceptor.dart:2-4,74-80`) → AppVersion (X-App-Version/Platform/Device-Id, 426/503) → Logging → Retry.
- Env: `lib/core/env/env.dart` solo define `APP_ENV`, `API_BASE_URL` (default `https://testapi-v2.porcuotas.app/api`, `:35-38`), `API_TIMEOUT_SECONDS`, `API_RETRY_MAX_ATTEMPTS`, `TOKEN_APP`, Sentry. `env.example.json:1-12` idem. `env.json` no está en el repo (gitignored).
- **No existe ningún cliente/base URL hacia `apibaguer.azurewebsites.net` ni otro host de API** en `lib/` (grep de `apibaguer|azurewebsites|baseUrl` vacío salvo `Env.apiBaseUrl`). El otro `Dio(...)` es `SvgRemotoLoader` sin interceptores ni token, solo para SVG públicos (`lib/shared/widgets/icono_remoto.dart:69-73`).
- Arquitectura documentada: la app consume **solo** api-quac-v2 (`docs/arquitectura.md:13`, tabla de servicios `:159-166`); apibaguer (CRM) está **detrás** de api-quac-v2 (`docs/proyecto/arquitectura.md:55-70`). Precedente: Status QUAC del CRM se expone como proxy `GET /v2/status_quac` en api-quac-v2 (ADR-005 `docs/proyecto/decisiones.md:97-112`; app: `lib/features/status_quac/data/status_quac_api.dart:29`), y la app nunca manda el NIT.
- Si se consume apibaguer directo desde la app haría falta: `APIBAGUER_BASE_URL` nuevo en `Env` + env*.json, un segundo `Dio` provider sin `AuthTokenInterceptor` de api-quac-v2 (su 401 cerraría la sesión del cliente) y una auth que apibaguer acepte. apibaguer **no** acepta el Bearer Passport de api-quac-v2. Referencia en el workspace: MobileBaguer (app interna) llama `https://apibaguer.azurewebsites.net` (`repos/flutter/MobileBaguer/lib/core/constants/api_configs.dart:113-117`, `ApiType.extraCupo`) obteniendo un JWT con `POST Authenticate` usando **usuario/contraseña estáticos embebidos en la app** (`repos/flutter/MobileBaguer/lib/core/network/interceptors.dart:235-247`; `apibaguer_az_urls.dart:2`). Replicar eso en una app pública de clientes expondría credenciales de servicio del CRM y permitiría pedir certificados de cualquier NIT → **recomendación: proxy en api-quac-v2** (`/v2/certificados/...`) que resuelve el NIT desde el token y llama `/api/CertificadosCartera/...` server-side, igual que ADR-004/005. Esto implica trabajo/REQ en api-quac-v2 (backend no está en el workspace: `repos/quac/` solo tiene app-quac-v2).
- No encontré `CertificadosCartera` en `repos/legacy/ApiBaguer` ni en otros repos del workspace (solo `Form/CertificadosForm.cs`, `Controllers/ServicioAlClienteController.cs` mencionan certificados) → el contrato de los endpoints hay que pedirlo/confirmarlo.

## 4. NIT/documento del cliente

- No hay provider de «cliente actual» con documento en memoria tras el arranque. Fuentes:
  - `SecureStorageService.getDocumento()` clave `aq.documento` (`lib/core/auth/secure_storage_service.dart:15, 97-106`); se escribe en login (`lib/features/auth/domain/auth_repository.dart:194, 467, 608`) y migración legacy (`lib/core/migracion_legacy/migracion_legacy.dart:112`). Se conserva al cerrar sesión (`secure_storage_service.dart:153`).
  - SharedPreferences `PrefsKeys.docUser` (`lib/core/storage/prefs_keys.dart:20`), escrito en `auth_repository.dart:495`.
  - `AuthStateAuthenticated.documento` (`lib/features/auth/domain/auth_state.dart:63-70`) solo existe justo tras login, no tras arranque con token (el redirect decide con `authBootstrapProvider`).
  - Consumidores actuales de `getDocumento()`: `lib/features/mas/domain/mas_providers.dart`, `lib/shared/acciones/ejecutar_accion.dart`, SCR-019.
- Patrón de todos los endpoints del cliente (paz y salvo, home, status_quac): **la app no envía el documento; api-quac-v2 lo saca del token**. Los NIT de comercios sí viajan desde la app (`/v2/cartera?comercio=<nit>`, `lib/features/cartera/data/cartera_api.dart:20-24`).

## 5. Patrones a seguir

- Estructura feature-first `data/ (api, dtos, exceptions) · domain/ (providers, estado sealed) · presentation/ (screens, widgets) · routing/` — `docs/convenciones.md:13-39`; DTO manual `:40`, sealed `:82`, providers `:129`, consumir endpoint `:165`, ruta `:219`, tests `:266`, commits `:290`.
- Principios: `docs/arquitectura.md:40-53` (feature-first, promoción a shared, errores tipificados por escenario, «nada se instala por adelantado»).
- ADR-014 sin codegen: `docs/proyecto/decisiones.md:264+` (DTOs fromJson manual, sealed + switch, Notifier/AsyncNotifier manuales).
- Frontera de sesión: sumar el provider nuevo a `invalidarDatosDeUsuario` (`lib/features/auth/domain/invalidar_datos_usuario.dart:20-29`) y `ref.listen(sesionEpocaProvider)`/generación en operaciones en vuelo (`docs/arquitectura.md:201-224`; test de referencia `test/features/cupo/domain/aumento_cupo_sesion_test.dart`).
- Rutas fuera del shell: `<feature>Routes()` + constante en `routes.dart` + spread en `app_router.dart`.
- Doc de cierre por REQ en `docs/iteraciones/aq-0xx-*.md` + índice `docs/iteraciones/README.md:21`; README por feature (ej. `lib/features/mas/README.md`).
- ADRs relevantes en `docs/proyecto/decisiones.md`: ADR-004 (endpoints por vista, `:64`), ADR-005 (CRM detrás de api-quac-v2, `:97`), ADR-008 (Más server-driven, `:151-163`, cita ocultar paz y salvo con deuda `:160`), ADR-010 (MVP Más: Paz y salvo y Certificados como webview, `:200-210`; ya superado por AQ-007.6 para paz y salvo), ADR-014 (`:264`). No hay `AGENTS.md`/`CLAUDE.md` dentro del repo.

## 6. Ítem del menú

- En el código no existe «Certificados y paz y salvo» (grep `certificad` en lib/test solo da la pantalla de AQ-007.6 y fixtures «Certificado de paz y salvo»). La etiqueta la publica **get-web** vía `GET /v2/mas/menu` (`lib/features/mas/README.md:3, 11, 35`; `accion_menu.dart:86`): la app solo pinta `etiqueta` del servidor.
- Inventario legacy: «Solicitar paz y salvo» → webview `clientes.quac.co/paz-y-salvo` y «Certificados» → webview `clientes.quac.co/certificados` (`docs/proyecto/inventario-app.md:976-977`). Es probable que get-web ya tenga un ítem «Certificados» webview; AQ-017 los fusionaría.
- Agregar pantalla nativa nueva: (1) constante en `lib/core/routing/routes.dart` + `<feature>Routes()` en `app_router.dart`; (2) clave nueva en `CatalogoPantallas.rutas` (`lib/features/mas/domain/catalogo_pantallas.dart:10-24`) + test en `test/features/mas/domain/catalogo_pantallas_test.dart`; (3) en get-web publicar ítem `tipo: native`, `destino: <clave>`, `etiqueta: «Certificados y paz y salvo»`, `condicion` (quitar `sin_deuda` si aplica a clientes con deuda). Versiones viejas de la app omiten claves que no conocen. Alternativa sin cambio en get-web: reusar la clave `paz_y_salvo` y apuntar `Routes.masPazYSalvo` a la nueva pantalla (pero la condición `sin_deuda` seguiría ocultándola a quien tenga deuda).
