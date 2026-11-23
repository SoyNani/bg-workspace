# PBX-001 · Brainstorming — Cartera: llevar el tablero de llamadas PBX de la app legacy a la app Flutter

> **Fecha:** 2026-11-13 · **Tamaño:** arquitectónico · **Nace de:** {pendiente}
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «migra el modulo de pbx de la app legacy a la app de flutter y el backend, creando una rama nueva tantro en mobileflutter como en connectionDev»
> — arquitecto, `/iniciar PBX-001`, 2026-11-13.

Contexto previo de la misma sesión (arquitecto): «En el menú principal, el botón "Cartera" abre un submenú y dentro de Cartera esta Recaudo. reestructuracion, sms y pbx, con un informe de llamdas de juridico y ordinaria y sin cola, y flujo de llamadas.»

## 2. Terreno verificado

Legacy, leído en esta sesión:
- `legacy/App`: menú Cartera → opción «Cartera» (permiso `RECA`) abre un WebView a `ApiBaguer` `RecaudoCartera/Informe?Token=…`. Entrada validada con `usuario/validarPermiso` (`PermisoModuloPorUsuario` + bloqueos de versión, rutero, horas extras, gastos).
- `legacy/ApiBaguer` `Views/RecaudoCartera/Informe.cshtml`: pestañas Recaudo, Reestructuración, SMS, PBX; sin permiso por pestaña.
- Pestaña PBX: `POST RecaudoCartera/Colas` (sin validar token) → `ws_colas.php` (parámetro `IPSERVIDORIVR_ANTERIOR`) y `ws_informe_llamadas.php` (parámetro `IPSERVIDORIVR`, con `fechaInicial`/`fechaFinal`). Muestra colas (extensión y descripción), Llamadas IVR (timbrando/hablando), Informe Llamadas y Flujo Llamadas; estos dos llegan como HTML ya armado por el servidor de voz. Filtro por fecha. El WebSocket que llenaba colas y troncal está comentado.

Flutter, por subagente (sonnet) el 2026-11-13. `git fetch` falló en los dos repos («Repository not found»): `origin/*` es la última sincronización.
- `MobileBaguer`: ya existe el módulo `CARTERA` con submódulos `EST_RECAUDO` (`/estadistica_recaudo`), `EST_EXT` (`/externos`) y `CART_INFO` (`/cartera_informes`, «Informes de Cartera», cuotas pendientes). Mapa código → ruta en `core/services/modules_service.dart`; guarda de ruta en `core/services/navigation_guard_service.dart`; permisos de sesión por `GET Usuario/permisos`. Patrón de filtro de fechas: `cartera/Externos/widgets/date_range_filter.dart`. `webview_flutter` instalado, ningún módulo de cartera lo usa. Rama local `feature/unificar-permisos`, 68 commits detrás de `origin/dev`.
- `ConnectionAPI`: sin rastro de IVR/PBX. Parámetros con `IParametroService.ObtenerParametroAsync` (`BERP_Parametros`). Permisos con `IValidadorPermisos.ExigirSubmoduloAsync` (403); `CodigosSubmodulo` solo tiene `CXP_PROV`. Patrón con rango de fechas: `Controllers/Estadisticas/ExternosController.cs`; HTTP saliente: `ApiBaguerExternaService.cs`. Sin `AGENTS.md`.
- Ramas: ninguna `feature/*` toca PBX, IVR, llamadas ni recaudo. `feature/UP-001` y `feature/unificar-permisos` tocan permisos en `MobileBaguer`.

Muestra real, `POST apidev.appbaguer.com.co/RecaudoCartera/Colas` (2026-11-13; respuestas guardadas en el scratchpad de la sesión, no versionadas):
- 12-nov a 12-nov, menos de 60 s: `colas` = 3 objetos `{extension, descr}` sin cifras (9002 Crédito y Cartera – Cliente Externo, 9017 JURIDICO, 9018 CARTERA BG). `llamadas.total_llamadas` = filas HTML `<th colspan=2>GRUPO</th>` seguidas de `<td>estado</td><td>cifra</td>`: JURIDICO y ORDINARIA con 4 estados (no contestó 12333, atendió 1140, interactuó en IVR 176, abandonó menú IVR 6283), SIN COLA con una fila de etiqueta vacía (82). `llamadas.flujo_llamadas` = filas `<td>opción</td><td>cifra</td>` (Estado Cuenta 384, Whatsapp sofia 103, Link de pago 80, Agente 99).
- 11-nov a 11-nov: tardó 100 s y `llamadas` llegó vacío (`"llamadas": }`, JSON inválido): el informe del servidor de voz puede pasar los 100 s del cliente de legacy.
- Colas sin cifras y troncal (timbrando/hablando) vacía: en legacy los llenaba un WebSocket comentado.
- Menú de Gastos: `GastosMenuWidget` (`auditoria/gastos/widgets/gastos_menu_widget.dart`), menú flotante propio disparado por un ícono de la barra superior; no es compartido (hay copia en `cedi/sugeridos`) y no filtra por permiso.
- Autorización en `ConnectionAPI`: los controllers de Cartera y Estadísticas usan solo `[Authorize]`; `IValidadorPermisos` aparece solo en handlers de Gastos, CEDI, Financiera y RR. HH.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | Forma real de la respuesta de `ws_colas.php` y `ws_informe_llamadas.php` (JSON, HTML) | resuelta en §2 (muestra real) |
| 2 | Si el servidor de `ConnectionAPI` (Linux) alcanza la URL del parámetro `IPSERVIDORIVR` | abierta: se verifica en la primera task del plan |
| 3 | Si el filtro de fechas cambia las cifras del servidor de voz | abierta: la segunda consulta no respondió a tiempo |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | El alcance es solo la pestaña PBX; Recaudo, Reestructuración y SMS quedan fuera | Pedido explícito del arquitecto | 2026-11-13 |
| D2 | Tamaño arquitectónico, REQ nuevo (no hijo) | Pantalla nueva en Flutter, endpoint nuevo en `ConnectionAPI` e integración con el servidor de voz | 2026-11-13 |
| D3 | No hay usuario identificado; se replica lo que muestra legacy, sin rediseñar por perfil | El arquitecto no conoce los usuarios; solo pidieron migrar PBX | 2026-11-13 |
| D4 | PBX es una pestaña de Estadística recaudo (`EST_RECAUDO`), sin permiso propio | Igual que legacy, donde PBX vive dentro del informe de `RECA` | 2026-11-13 |
| D5 | Informe Llamadas y Flujo Llamadas se muestran nativos: `ConnectionAPI` convierte la respuesta del servidor de voz en JSON | Consistencia con el tema de la app; exige conocer la respuesta real (incógnita 1) | 2026-11-13 |
| D6 | Colas y Llamadas IVR se consultan a demanda (al abrir, al deslizar y al cambiar fechas), sin WebSocket ni auto-refresco | El WebSocket de legacy está comentado; lo más simple | 2026-11-13 |
| D7 | `feature/PBX-001` nace de `dev` en `MobileBaguer` y en `ConnectionAPI` | Ninguna rama viva toca PBX ni recaudo | 2026-11-13 |
| D8 | Estadística recaudo cambia de vista con un ícono en la barra superior que despliega un menú flotante de opciones (Recaudo, PBX), como en Gastos; crece agregando opciones | Pedido del arquitecto; Reestructuración y SMS se sumarán así | 2026-11-13 |
| D9 | El endpoint nuevo exige solo JWT (`[Authorize]`), sin validar submódulo | Es la práctica del proyecto: los controllers de Cartera y Estadísticas solo usan `[Authorize]` | 2026-11-13 |
| D10 | Al abrir PBX, el rango de fechas es hoy a hoy | Muestra la operación del día | 2026-11-13 |
| D11 | PBX muestra Informe Llamadas y Flujo Llamadas con filtro de fechas; Colas y Llamadas IVR no se migran. Revisa a D6 | El arquitecto pidió «lo que sea necesario»; esos dos bloques hoy salen vacíos en legacy | 2026-11-13 |
| D12 | El menú flotante se copia del de Gastos dentro de cartera; Gastos y CEDI no se tocan | Decisión del arquitecto | 2026-11-13 |
| D13 | Una fila del informe que llega sin nombre (SIN COLA) se muestra solo con su cifra, sin etiqueta | Igual que legacy | 2026-11-13 |
| D14 | El backend consulta solo `ws_informe_llamadas.php` (parámetro `IPSERVIDORIVR`); `ws_colas.php` no se usa | Consecuencia de D11 | 2026-11-13 |
| D16 | PBX también muestra Colas (extensión y nombre) y Llamadas IVR (timbrando y hablando, con «—» mientras el servidor no envíe cifras), en el orden de legacy: Colas, IVR, filtro, Informe, Flujo. El backend consulta también `ws_colas.php` (`IPSERVIDORIVR_ANTERIOR`). Revisa a D11 y D14 | El arquitecto los ve en legacy y pide que estén | 2026-11-13 |
| D15 | La consulta espera hasta 120 s; si no hay respuesta o llega vacía, PBX muestra «El servidor de llamadas no respondió. Intenta de nuevo» con botón Reintentar, y la vista Recaudo no se afecta | El servidor de voz tardó 100 s y devolvió vacío el 11-nov | 2026-11-13 |
