# AQ-017: Certificados y paz y salvo: el cliente pide desde la app el certificado de cada comercio donde tuvo crédito

> **Repos:** `quac/app-quac-v2` · **Autor:** Laura L · **Fecha:** 2026-11-26 · **Estado:** aprobada
> **Nace de:** `develop` · **Rama:** `feature/AQ-017-certificados` (D9) · **Roadmap:** `docs/proyectos/AQ-app-quac-v2/roadmap.md`
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Requisitos de negocio: `Paz y Salvos v1 22sep.pdf`, resumidos en [`anexo-requisitos-pdf.md`](anexo-requisitos-pdf.md) (R1–R22). Terreno del código: [`anexo-terreno-codigo.md`](anexo-terreno-codigo.md). Mockup: `docs/mockups/AQ-017-certificados-paz-y-salvo.html`.

## 1. Resumen

Hoy la app QUAC v2 solo ofrece el «Certificado de paz y salvo» de AQ-007.6: una pantalla sin elección de comercio que solo ve el cliente sin deuda. El documento de negocio (PDF, RF-01 a RF-04) pide que el cliente vea los comercios donde tuvo obligaciones y que, en cada uno, el sistema le envíe al correo registrado el documento que le corresponde según su situación (paz y salvo, estado de cuenta o constancia de cesión), dentro de las 48 horas.

La solución agrega en el menú Más la opción «Certificados y paz y salvo». Esa opción lista los comercios del cliente; al tocar uno se ven sus obligaciones y el botón «Solicitar certificado». La app consume los servicios de certificados de cartera que api-quac-v2 ya expone frente al CRM Baguer. La app no decide qué documento se genera: lo decide el sistema (RF-03). Lo de AQ-007.6 sigue igual (D8).

## 2. Resultado esperado

- [ ] En el menú Más aparece la opción «Certificados y paz y salvo» y abre la lista de comercios del cliente.
- [ ] La lista muestra cada comercio solo con su ícono, sobre un fondo circular de tono claro, y su nombre.
- [ ] Al tocar un comercio se ven sus obligaciones con los datos del servicio y el botón «Solicitar certificado».
- [ ] Al solicitar, el cliente ve la confirmación con el correo enmascarado y el plazo de 48 horas.
- [ ] Si el servicio rechaza la solicitud (por ejemplo, porque ya hay una en curso), el cliente ve el mensaje que devuelve el servicio y el botón sigue activo.
- [ ] Si la solicitud falla por el servicio, el cliente ve la línea de atención de ese comercio; si es POR CUOTAS con cupo activo y sin saldo, ve el aviso para pedir la cancelación a servicio al cliente.
- [ ] Carga, lista vacía, error de conexión y falla del servicio tienen su propia pantalla, con opción de reintentar donde aplica.
- [ ] La pantalla de paz y salvo de AQ-007.6 sigue funcionando sin cambios.

## 3. Criterios de aceptación

1. Dado un cliente con sesión activa, cuando toca «Certificados y paz y salvo» en el menú Más, entonces la app consulta los comercios con su número de documento y muestra un indicador de carga mientras responde.
2. Dado que el servicio de comercios devuelve `[{empresa: 1, nombre: "BAGUER"}, {empresa: 2, nombre: "POR CUOTAS"}]`, cuando termina la carga, entonces se ven dos filas, «BAGUER» y «POR CUOTAS», cada una con su ícono sobre un fondo circular claro y sin ningún otro dato.
3. Dado que el servicio de comercios devuelve una lista vacía, entonces se ve el estado «sin historial» y no se ve ninguna fila.
4. Dado que no hay conexión o el servicio de comercios falla, entonces se ve el estado de error con el botón «Reintentar», y al tocarlo se repite la consulta.
5. Dado un comercio de la lista, cuando el cliente lo toca, entonces la app consulta su detalle con el código `empresa` de ese comercio y muestra cada obligación con número, comercio, valor del cupo, saldo, estado de cartera y estado del cupo, tal como los devuelve el servicio, sin traducir ni inventar valores.
6. Dada una obligación con `cedidaATuAval = true`, entonces su fila muestra «Transferida a TUAVAL S.A.S.» (texto del PDF, R22).
7. Dado el detalle de un comercio, cuando el cliente toca «Solicitar certificado», entonces el botón pasa a «Enviando solicitud», no se puede tocar otra vez y la app envía una sola solicitud para ese comercio.
8. Dada una solicitud exitosa con `emailEnmascarado = "j***@correo.com"`, entonces se ve la confirmación con ese correo y el plazo de 48 horas. Si el servicio trae `mensaje`, se muestra ese texto; si no, el texto literal del PDF: «recibirá el documento en su correo dentro del tiempo las siguientes 48 horas».
9. Dado que el servicio responde 400 al solicitar, entonces se ve el texto que devuelve el servicio como aviso en el detalle y el botón «Solicitar certificado» sigue activo (D10).
10. Dado que el servicio responde 502 o no hay conexión al solicitar, entonces se ve el estado de falla con «Reintentar» y la línea de atención del comercio tomada de las plantillas del PDF (R21): BAGUER 01 8000 423550 / 300 921 9501, POR CUOTAS (607) 7000 225, TUAVAL (607) 700 0228.
11. Dado un cliente de POR CUOTAS con cupo activo y sin saldo, cuando solicita, entonces además de la confirmación ve el aviso de que la cancelación del cupo y el paz y salvo se piden a servicio al cliente de POR CUOTAS: (607) 7000 225, contacto@quac.com.co (D7). El dato que identifica este caso está por confirmar con backend (§8); sin ese dato el aviso no se implementa.
12. Dado que el servicio de certificados responde 401, entonces se ve el estado de falla y el cliente **no** pierde su sesión.
13. Dado un cliente que también tiene la opción de AQ-007.6, cuando abre esa pantalla, entonces funciona igual que antes de este REQ.

## 4. Alcance

**Incluido:** opción del menú, lista de comercios, detalle con obligaciones, solicitud del certificado, confirmación, aviso de rechazo, estados de carga, vacío y error. Desde el 2026-11-30/12-01 (D7, cambio de la arquitecta): bloque «¿Necesitas el paz y salvo?» en la confirmación de POR CUOTAS, «Antes de cancelar tu cupo» (`AntesDeCancelar`) con «Continuar» y «Conservar mi cupo», preguntas del motivo (`PreguntasCancelacion`) y PQR de la cancelación por `POST /v2/pqr`.

**Excluido:**
- La cancelación del cupo en sí: la hace servicio al cliente a partir de la PQR; la app no consume `CancelacionCupo` (D7).
- Historial de solicitudes (servicio `Solicitudes`): no lo pidió el arquitecto.
- Ver o descargar el documento en la app: llega por correo (RF-04).
- Generar el documento o elegir su tipo: lo hace el CRM (RF-03).
- Cambios en api-quac-v2 o en el CRM: van fuera de este workspace.
- Retirar AQ-007.6: no se toca (D8).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Flujo 1: «Certificados y paz y salvo» → lista de comercios → solicitud en cada comercio | Dos pantallas nuevas (lista y detalle) y sus estados |
| D2 | El código va en `quac/app-quac-v2`; los documentos en este workspace | — |
| D3 | Los requisitos salen del PDF y los contratos de `README.MD` y `Documentacion servicios apibaguer.md` | Ningún valor de estado ni texto que no esté en esas fuentes |
| D4 | La app consume el proxy de api-quac-v2 `/v2/crmbaguer/CertificadosCartera` con los headers `TokenAPP` (el de toda la app; el proxy lo valida desde el 2026-12-02) y `Authorization: Bearer` de la sesión (`TokenCrmBaguer` se retiró el 2026-12-02); backend toma el NIT del Bearer (contrato cambiado el 2026-11-27, T5) | Valor del token en la configuración de entorno, nunca en el repo; cliente HTTP propio del feature, para que un 401 no cierre la sesión |
| D5 | Se lista lo que devuelve `Empresas`, y en la interfaz se llaman «comercios» | Fila: ícono sobre un círculo claro y nombre, nada más |
| D6 | El detalle muestra las obligaciones y el botón «Solicitar certificado»; el documento lo decide el sistema | La app no interpreta `tipoDocumento` ni `documento` para decidir |
| D7 | ~~La cancelación de cupo de POR CUOTAS va en un REQ aparte~~ Cambiada 2026-11-30/12-01 por la arquitecta: el cliente de POR CUOTAS pide el paz y salvo desde la confirmación; ve «Antes de cancelar tu cupo», responde las preguntas y la app radica una PQR por `POST /v2/pqr` (contrato «Documentacion servicio registrar PQR.md») | Se consumen `AntesDeCancelar`, `PreguntasCancelacion` y `/v2/pqr` (`nit_comercio` = `nitEmpresa` de `Empresas`, descripción «encabezado + pregunta: respuesta»); no `CancelacionCupo`. El bloque sale por el nombre del comercio hasta que llegue el dato de §8 punto 7 (T4) |
| D8 | AQ-007.6 no se borra ni se modifica; lo nuevo entra por la opción del menú | Clave de pantalla nueva en el catálogo; no se toca la clave `paz_y_salvo` ni su pantalla |
| D9 | Rama `feature/AQ-017-certificados`, limpia desde `develop` | — |
| D10 | Ante el rechazo de una solicitud, el botón sigue activo y se muestra el mensaje del servicio | Sin campo nuevo en el backend |

## 6. Contratos

Base: `{API_QUAC_V2}/api/v2/crmbaguer/CertificadosCartera`. Headers `TokenAPP`, `Authorization: Bearer` de la sesión y `Accept: application/json` (sin `TokenCrmBaguer` desde el 2026-12-02; sin `TokenAPP` responde 401 «TokenApp inválido.»). Éxito: `{status: "success", data}`. El `nit` es el documento del cliente en sesión, solo dígitos.

| Qué | Repo | Cambio |
|---|---|---|
| `GET /Empresas` → `[{empresa, codigo, nombre}]` | api-quac-v2 (existe) | se consume |
| `GET /{empresa}` → `{nombreEmpresa, tipoDocumento, documento, puedeSolicitarPazYSalvo, cancelacionPendiente, obligaciones[{numero, comercio, valorCupo, saldo, estadoCartera, estadoCupo, cedidaATuAval, fechaCesion}]}` | api-quac-v2 (existe) | se consume; la app usa `obligaciones` |
| `POST /{empresa}/Solicitar` (sin cuerpo) → `{idSolicitud, enviado, emailEnmascarado, mensaje, …}` | api-quac-v2 (existe) | se consume |
| `GET /{empresa}/AntesDeCancelar` → `{titulo, descripcion, items[]}`; `GET /PreguntasCancelacion` → `[{idPregunta, orden, texto, tipo, opciones, obligatoria}]`; `409` con texto plano por regla de negocio | api-quac-v2 (existe) | se consume (D7); el 409 se muestra como el 400 |
| `POST {API_QUAC_V2}/api/v2/pqr` con `TokenAPP` + Bearer, cuerpo `{nit_comercio, descripcion}` → `{n_ticket, uuid}`; 401, 422, 429 (escenario 802), 502 (escenario 900) | api-quac-v2 (existe desde 2026-12-01 en pruebas) | se consume (D7) |
| Errores: 400 con el cuerpo del CRM (texto), 401 por token inválido o sin sesión, 404 por ruta inexistente, 502 si el CRM no responde | api-quac-v2 (existe) | la app los mapea a los estados de §3 |
| Validación de que el `nit` sea el del cliente en sesión | api-quac-v2 | modificado: en curso por backend (D4) |
| ~~Variable de entorno del token CRM en la configuración de la app~~ | app-quac-v2 | retirada el 2026-12-02 (`TOKEN_CRM_BAGUER` ya no se usa) |
| Clave de pantalla nativa nueva en el catálogo del menú | app-quac-v2 | nueva |
| Ítem «Certificados y paz y salvo» `tipo: native` con la clave nueva en el menú Más | get-web | nuevo (fuera de este workspace) |

## 7. Despliegue

**Linaje:** `feature/AQ-017-certificados` nace de `develop` (= `origin/develop` `be2e418`), que ya contiene AQ-007.6 y el resto del tren mobile. Tren: —.
**SQL / DDL:** sin SQL.
**Pre-requisitos operativos:**
- ~~OPS-AQ-017-1: el valor de `TokenCrmBaguer` de cada ambiente queda en `env.json`.~~ Ya no aplica: el token se retiró el 2026-12-02. Igual conviene rotar o dar de baja el valor de pruebas, porque se compartió en un chat.
- OPS-AQ-017-2: backend despliega en producción las rutas sin NIT que lo toman del Bearer (D4, T5) antes de publicar la app.
- OPS-AQ-017-3: get-web publica el ítem del menú con la clave nueva, después de que la versión de la app esté en tiendas.

**Orden de deploy entre repos:** api-quac-v2 (validación) → app en tiendas → ítem en get-web.

## 8. Dependencias y deuda

- **Depende de:** el proxy de api-quac-v2 en el ambiente de pruebas. Sin él no se demuestran los criterios 1–13 contra el servicio real; las pruebas usan fakes.
- **Toca lo mismo que:** AQ-007.6 comparte el catálogo de pantallas y el menú Más; solo se agrega una clave (D8).
- **Por confirmar con backend** (la app no supone ninguno; muestra el valor tal cual o, donde no hay dato, no implementa la regla):
  1. Que `nombre` del comercio llegue siempre lleno (en el ejemplo de la doc llega vacío).
  2. Lista de valores posibles de `estadoCartera` y `estadoCupo`.
  3. Formato de `numero`, `comercio` y `fechaCesion` de la obligación.
  4. Texto del 400 en el detalle (hoy texto plano).
  5. Contenido de `mensaje` y `documento` en Solicitar, y si `mensaje` llega siempre.
  6. Cómo distinguir «ya hay una solicitud en curso» de otros 400, y su texto.
  7. Qué dato identifica a POR CUOTAS con cupo activo y sin saldo (criterio 11).
  8. Cómo se relaciona el código `empresa` con el comercio del PDF para la línea de atención del criterio 10 (hoy solo por `nombre`).
- ~~**Deuda documentada:** el token estático queda compilado en la app.~~ Resuelta el 2026-12-02: la app ya no lleva `TokenCrmBaguer`.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada 2026-11-26 |
| Plan | aprobado 2026-11-26 (T1–T4) |
| Implementación | T1–T3 y T5 + ajustes 2026-11-30/12-01 en `feature/AQ-017-certificados`; T4 bloqueada |
| Auditoría | APPROVED 2026-12-01 (`auditoria.md`); P2 del back tras la PQR corregido |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
