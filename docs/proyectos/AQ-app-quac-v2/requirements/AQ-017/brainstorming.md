# AQ-017 · Brainstorming — Paz y salvo: el cliente pide el certificado de cada comercio desde la app

> **Fecha:** 2026-11-26 · **Tamaño:** arquitectónico · **Nace de:** `develop` (rama `feature/AQ-017-certificados`)
> Registro de la entrevista. La spec lo referencia; no lo repite.
> Antecedente: brainstorming del 2026-11-13 en `ecommerce-workspace/docs/proyectos/AQ-app-quac-v2/requirements/AQ-017-paz-y-salvo/brainstorming.md` (D1–D7 de esa sesión, revisadas abajo).

## 1. Idea verbatim

> «con base en los endpoints que estan definidos en local_docs\AQ-017\README.MD necesito que inicies la implementacion de la funcionamlidad en la app nueva de quac app-quac-v2, teniendo como base el diseño finla que s ehizo con el flujo A en file:/G:/mobileProject/ecommerce-workspace/docs/mockups/AQ-017-presentacion.html#flujo donde se elije la empresa y al dar clcik el servicio pide el paz y salvo, eso debe quedar en el repo de app-quac-v2, todas las spec y mock y documentacion de la funcionalidad debe quedar en el proyecto de appbaguer-wordkspace»
>
> «dale, usa flujo 1 y crea el proyecto AQ aquí, guiate de repos\quac\app-quac-v2\local_docs\AQ-017\Paz y Salvos v1 22sep.pdf para los requerimeintos, el usaurio selecciona la opcion certificados y paz y salvo y se le lsitan los comercios luego en cada comercio es donde se solciita certificado, revisa lso endspoints que tengo y si fata uno dime cual para implementarlo»
>
> — Laura L, 2026-11-26

## 2. Terreno verificado

Detalle con ruta:línea en `anexo-terreno-codigo.md` y `anexo-requisitos-pdf.md` (R1–R22, cruce con endpoints).

- **Git:** `develop` local = `origin/develop` = `be2e418`. No hay ramas de paz y salvo, AQ-007.6 ni AQ-017. release/4.1.0, AQ-019 y AQ-031-1 ya están en develop: la punta del tren mobile es `develop`.
- **AQ-007.6 ya está en develop** (merge `aaf166e`): `lib/features/paz_y_salvo`, `POST /v2/paz-y-salvo` sin body, 7 estados, ruta `/mas/paz-y-salvo`, clave `paz_y_salvo` en `catalogo_pantallas.dart:16`, condición `sin_deuda`.
- **HTTP:** un solo `dioProvider` hacia `Env.apiBaseUrl` (api-quac-v2), Bearer Passport, y un 401 cierra la sesión. No hay cliente ni base URL hacia `apibaguer.azurewebsites.net`.
- **apibaguer no acepta el token de la app.** MobileBaguer lo consume con usuario y clave estáticos (`POST Authenticate`). Llamarlo desde una app pública expone esas credenciales y deja pedir certificados de cualquier NIT, porque el NIT va en la ruta.
- **Precedente:** el CRM va detrás de api-quac-v2 (ADR-004/005 del repo; Status QUAC usa `/v2/status_quac` sin mandar el NIT).
- **`CertificadosCartera`** no aparece en ningún repo del workspace, tampoco en `legacy/ApiBaguer`. Solo está el export de Swagger, con ejemplos vacíos.
- **El API lista empresas** (BAGUER, POR CUOTAS, TUAVAL), no comercios. El PDF también (R1, R3). El comercio es un campo de cada obligación.
- **Documento del cliente:** se lee de `SecureStorageService.getDocumento()`; ningún endpoint actual lo manda.
- **Menú:** get-web publica la etiqueta en `/v2/mas/menu`. Una pantalla nativa nueva necesita ruta, clave en `CatalogoPantallas.rutas` con su test e ítem `tipo: native` en get-web.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | ¿La app llama a apibaguer directo o por un proxy en api-quac-v2? | resuelta en D4 |
| 2 | ¿Se listan empresas (lo que dan el PDF y el API) o comercios? | resuelta en D5 |
| 3 | ¿Variante A (mostrar documento y correo antes de enviar) o B (enviar directo)? | resuelta en D6 |
| 4 | ¿Entra la cancelación de cupo de Por Cuotas (PC6: preguntas + PQR) en este REQ? | abierta |
| 5 | ¿AQ-007.6 se retira (clave `paz_y_salvo`, `sin_deuda`) o se reapunta? | abierta |
| 6 | Campos que faltan en los endpoints (anexo §D) | se resuelven tras 1–4 |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Se usa el flujo 1 de `AQ-017-presentacion.html#flujo`: «Certificados y paz y salvo» → lista de comercios → en cada comercio se solicita el certificado | Elección del arquitecto | 2026-11-26 |
| D2 | El código va en `quac/app-quac-v2`; spec, mockup y documentación en este workspace, proyecto `docs/proyectos/AQ-app-quac-v2/` | Orden del arquitecto | 2026-11-26 |
| D3 | Los requisitos de negocio salen de `Paz y Salvos v1 22sep.pdf` (`repos/quac/app-quac-v2/local_docs/AQ-017/`) y los endpoints de `README.MD` y `Documentacion servicios apibaguer.md` de la misma carpeta | Orden del arquitecto | 2026-11-26 |
| D4 | La app consume el proxy de api-quac-v2 `/v2/crmbaguer/CertificadosCartera/...` (header `TokenCrmBaguer` en `env.json`, nunca en el repo). Backend está agregando la validación de que el NIT sea el de la sesión; la app no la resuelve | Ya existe el proxy; la seguridad la cierra backend | 2026-11-26 |
| D5 | La pantalla lista lo que devuelve `GET /{nit}/Empresas` (ej. BAGUER, POR CUOTAS) y en la interfaz se llaman **comercios** | Orden del arquitecto con el ejemplo de respuesta | 2026-11-26 |
| D7 | La cancelación de cupo de POR CUOTAS (PC6: consecuencias, preguntas, PQR, retención) va en un REQ aparte. En PC6, AQ-017 solicita el documento que dé el sistema y muestra un aviso de que la cancelación se pide por SAC | El PDF deja preguntas y estados de PQR «pendientes de definición» | 2026-11-26 |
| D8 | Lo de AQ-007.6 no se borra ni se modifica (pantalla, `POST /v2/paz-y-salvo`, clave `paz_y_salvo`, `sin_deuda`). Lo nuevo se agrega aparte y entra por la opción del menú, sin romper lo existente | Orden del arquitecto | 2026-11-26 |
| D9 | El código va en la rama `feature/AQ-017-certificados`, que sale limpia de `develop` sin reutilizar nada previo de AQ-017 | Orden del arquitecto | 2026-11-26 |
| D10 | Ante una solicitud repetida dentro de las 48 h, el botón sigue activo y, si el API responde que ya hay una en curso, se muestra el aviso con el plazo. No se pide campo nuevo al backend | Evita cambio de backend | 2026-11-26 |
| D6 | Al tocar un comercio se muestran sus obligaciones (`GET /{nit}/{empresa}`) y el botón «Solicitar certificado» (`POST …/Solicitar`); el sistema decide el documento y la confirmación dice a qué correo llega y el plazo de 48 h | Orden del arquitecto; el PDF (RF-03) deja la elección del documento al sistema | 2026-11-26 |
| D11 | Backend cambió el contrato del proxy: las rutas ya no llevan `{nit}` (`GET /Empresas`, `GET /{empresa}`, `POST /{empresa}/Solicitar`); el NIT sale del Bearer de sesión y se exigen `Authorization: Bearer` + `TokenCrmBaguer`. La app agrega el Bearer a su cliente propio y un 401 sigue sin cerrar la sesión (T5). Actualiza D4–D6 | Prueba en dispositivo: 404 «route could not be found»; la arquitecta lo confirmó en Postman | 2026-11-27 |
