# AQ-017 · Paz y salvo por comercio — requisitos vs endpoints

Fuentes: `Paz y Salvos v1 22sep.pdf` (texto extraído con pdftotext; páginas contadas por salto de página, ~17), `local_docs/AQ-017/README.MD` (6 endpoints `CertificadosCartera` en apibaguer.azurewebsites.net), `brainstorming.md` (D1–D7), `AQ-017-presentacion.html` flujo 1, y la lista P1–P12 de `AQ-017-paz-y-salvo.html:241-254`.

> **Choque de nombres:** en el mockup, «P1…P6» son filas de reglas de Por Cuotas **y también** preguntas a negocio P1–P12. Aquí uso **B1–B3 / PC1–PC6 / T1–T2** para las reglas y **P1–P12** solo para las preguntas.

---

## A. Requisitos del PDF

| # | Requisito | Pág. |
|---|---|---|
| R1 | Cubre 3 empresas: BAGUER S.A.S., POR CUOTAS S.A.S. y TUAVAL S.A.S. Documentos posibles: certificados, paz y salvos y constancias. | 1 |
| R2 | Canales: la APP QUAC (consultar empresas y solicitar) y el CRM WEB (consultar, generar, descargar y enviar). El CRM queda fuera por D5. | 1–2 |
| R3 | En la app, la sección muestra **solo las empresas con las que el cliente tuvo obligaciones históricas** (RF-01). | 1 |
| R4 | Al elegir la empresa se consultan (RF-02): N.º de obligación, valor del cupo, saldo por pagar, estado de cartera, estado del cupo y si hay cartera pendiente en TUAVAL **con su empresa de origen**. | 2 |
| R5 | En POR CUOTAS pueden existir varias obligaciones históricas; el documento las relaciona todas, con el estado de cada una (RF-02, §5.2.2). | 2, 4 |
| R6 | Es **el sistema** quien determina el documento con las reglas de cada empresa (RF-03). Tipos: Estado de Cuenta; Constancia de Cesión/Subrogación; Paz y Salvo; y, en POR CUOTAS, Estado de Cuenta con nota de Cesión/Subrogación en la obligación correspondiente. | 2 |
| R7 | **B1** (Baguer): con saldo pendiente → Certificado de Estado de Cuenta. | 3 |
| R8 | **B2**: sin saldo y con cartera pendiente en TUAVAL de origen BAGUER → Constancia de Cesión/Subrogación. | 3 |
| R9 | **B3**: sin saldo y sin cartera en TUAVAL → Paz y Salvo de BAGUER. En BAGUER hay «una sola obligación histórica por cliente» y «no tienen cupo activo». | 3 |
| R10 | **PC1/PC2/PC3** (Por Cuotas sin cupo activo): con saldo → Estado de Cuenta; sin saldo y con cartera en TUAVAL de origen PC → Estado de Cuenta con nota de cesión; sin nada → Paz y Salvo de POR CUOTAS. | 3 |
| R11 | **PC4/PC5** (con cupo activo): igual que PC1 y PC2. | 4 |
| R12 | **PC6** (con cupo activo, sin saldo y sin cartera en TUAVAL): se genera el Estado de Cuenta **y** se habilita la opción «solicitar el paz y salvo». | 4 |
| R13 | El Estado de Cuenta muestra N.º de obligación, valor del cupo, saldo por pagar y estado de cartera. | 4 |
| R14 | La cancelación del cupo (§5.2.3) solo aplica en el caso PC6. (1) Al final del Estado de Cuenta va un texto que permite pedir el paz y salvo. (2) Se muestra un mensaje sobre las consecuencias de cancelar. (3) El cliente continúa o desiste. (4) Si desiste ahí, se cierra **sin PQR** y el cupo sigue activo. (5) Si continúa, responde un formulario de **máximo 3 preguntas** sobre el motivo. (6) Se radica una PQR. (7) La retención pasa a SAC. (8) SAC gestiona la decisión del cliente. | 4–5 |
| R15 | Resultado de la retención: si el cliente desiste, se cierra la PQR sin paz y salvo y el cupo se conserva. Si confirma, se genera el paz y salvo, el **cupo queda en $0** y se cierra la PQR. Todo queda registrado. | 5 |
| R16 | Las preguntas definitivas y los estados detallados de la PQR están «pendientes de definición». | 5 |
| R17 | **T1** (TuAval): con saldo → Estado de Cuenta. **T2**: sin saldo → Paz y Salvo de TUAVAL. | 5 |
| R18 | Trazabilidad (§6), como mínimo: cliente, empresa, fecha y hora, tipo de documento, obligaciones incluidas, resultado de las validaciones, estado de la solicitud y resultado del envío. En una cancelación se suman la PQR, la retención, la decisión, el paz y salvo, el cupo y el cierre. | 5–6 |
| R19 | Entrega: el documento se envía al **correo registrado** del cliente (RF-04, §7). | 2, 6 |
| R20 | Mensaje literal (RF-04): «recibirá el documento en su correo dentro del tiempo las siguientes 48 horas». La interfaz debe informar el tiempo estimado de entrega (§7). | 2, 6 |
| R21 | Plantillas de los documentos con líneas de atención por empresa. BAGUER: 01 8000 423550 / 300 921 9501 / servicioalcliente@baguer.com.co. POR CUOTAS: (607) 7000 225 / contacto@quac.com.co. TUAVAL: (607) 700 0228 / servicioalcliente@tuaval.com.co. Ninguna se pinta en la app; sirven para el texto de soporte en errores. | 6–17 |
| R22 | Hay un estado «Transferida a TUAVAL S.A.S.» por obligación, que se muestra en la fila de la obligación (plantilla PC con nota). | 12–13 |

En los requisitos no hay reglas de quién puede pedir más allá de «tener historial» (R3). Tampoco hay límite de solicitudes ni de reenvíos, política de reintento del envío ni rechazo por deuda: con deuda se emite el Estado de Cuenta, no se bloquea.

---

## B. Pantallas y estados (flujo elegido: lista → detalle → solicitar → confirmación)

1. **Entrada en el tab Más, «Certificados y paz y salvo».** Sin decidir si se muestra a todos o solo con historial (D6). Si se muestra a todos, hace falta el estado vacío.
2. **Lista de empresas** (`GET /Empresas`).
   - Cargando.
   - Vacía: «No encontramos obligaciones a tu nombre» (flujo 1, nodo C1).
   - Con datos: una tarjeta por empresa. Le falta un badge de «solicitud en curso» o «cancelación en trámite».
   - Error 502/504 o de red: reintentar y ofrecer contacto con SAC (P12).
3. **Detalle de la empresa** (`GET /{nit}/{empresa}`).
   - Obligaciones: N.º, comercio, cupo, saldo, estado de cartera, estado del cupo y badge «Transferida a TuAval».
   - Varias obligaciones (Por Cuotas): «van en un mismo documento».
   - Con deuda (B1, PC1, PC4, T1): el documento detectado es el Estado de Cuenta. Se puede solicitar y no se bloquea.
   - Cartera cedida (B2, PC2, PC5): banner «tu cartera pasó a TuAval».
   - Variante A (D6): ficha con el documento detectado antes de enviar.
   - PC6: CTA secundaria «Solicitar paz y salvo», que lleva a la cancelación.
   - Cancelación pendiente (`cancelacionPendiente != null`): se muestra el estado de la PQR y se esconde la CTA de cancelar.
   - Ya solicitado (solicitud sin enviar de la misma empresa): «Ya en camino», sin crear otra (P8).
   - 400 (empresa inválida) y 502/504.
4. **Solicitar** (`POST /{nit}/{empresa}/Solicitar`): loading con el botón deshabilitado, para que no haya doble tap.
   - 200: confirmación.
   - 409: ya solicitado, va al estado «ya en camino».
   - 404: sin obligaciones o sin empresa.
   - 400 y 502/504: error.
5. **Confirmación**: tipo de documento, correo enmascarado y «lo recibirás en las próximas 48 horas». `mensaje` llega del API.
6. **Cancelación (solo PC6)**:
   - Consecuencias, con dos salidas: continuar, o desistir sin PQR (la app vuelve atrás y no llama al API).
   - Preguntas (`GET /PreguntasCancelacion`, máx. 3, con obligatorias y opciones).
   - Envío (`POST /{nit}/CancelacionCupo`).
   - Resultado: «Recibimos tu solicitud N.º PQR…, un asesor puede contactarte» (P7).
   - Errores: 409 (ya hay una cancelación pendiente), 404 y 400.
7. **Historial «Mis solicitudes»** (`GET /{nit}/Solicitudes`): estado por solicitud y N.º de PQR. Es opcional, pero da la trazabilidad visible.

---

## C. Requisito → endpoint

Endpoints del README (base `https://apibaguer.azurewebsites.net`; respuestas declaradas como `text/plain`, sin auth visible):

| Endpoint | Request | Response relevante |
|---|---|---|
| **E1** `GET /api/CertificadosCartera/{nit}/Empresas` | path `nit` (number) | `[{ empresa:int, codigo:string?, nombre:string? }]` · 200/502/504 |
| **E2** `GET /api/CertificadosCartera/{nit}/{empresa}` | `nit` number, `empresa` **string** | `nit, empresa, nombreEmpresa, tuvoObligaciones:bool, tipoDocumento:?(null en el ejemplo), documento:string?, puedeSolicitarPazYSalvo:bool, cancelacionPendiente:{idSolicitud, numeroSolicitud, fecha, empresa, nombreEmpresa, tipoDocumento:int, documento, estado, estadoDescripcion, numeroPqr}?, obligaciones:[{numero, comercio, valorCupo, saldo, estadoCartera, estadoCupo, cedidaATuAval:bool, fechaCesion}]` · 200/400/502/504 |
| **E3** `POST /api/CertificadosCartera/{nit}/{empresa}/Solicitar` | sin body | `idSolicitud, numeroSolicitud, tipoDocumento:int, documento, estado, estadoDescripcion, enviado:bool, emailEnmascarado, mensaje` · 200/400/404/409/502/504 |
| **E4** `GET /api/CertificadosCartera/PreguntasCancelacion` | — | `[{ idPregunta, orden, texto, tipo, opciones:[string], obligatoria }]` · 200/502/504 |
| **E5** `POST /api/CertificadosCartera/{nit}/CancelacionCupo` | body (`application/json-patch+json`) `{ respuestas:[{idPregunta, respuesta}], notas }` | `idSolicitud, numeroSolicitud, numeroPqr:int, estado, estadoDescripcion, fecha, mensaje` · 200/400/404/409/502/504 |
| **E6** `GET /api/CertificadosCartera/{nit}/Solicitudes` | — | `[{ idSolicitud, numeroSolicitud, fecha, empresa, nombreEmpresa, tipoDocumento:int, documento, estado, estadoDescripcion, numeroPqr }]` · 200/502/504 |

| Req | Cubre | Nota |
|---|---|---|
| R3 empresas del historial | E1 | OK. Le faltan la marca de solicitud en curso y el NIT de la empresa (ver D) |
| R4 obligaciones | E2 `obligaciones[]` | Le falta la **empresa de origen** de la cartera en TuAval (vista TuAval) y el saldo cedido |
| R5 varias obligaciones | E2 (array) | OK |
| R6–R12, R17 documento por regla | E2 `tipoDocumento`/`documento`; E3 lo confirma | OK en concepto. `tipoDocumento` no tiene catálogo y su tipo es distinto en E2 y E3. Falta la regla aplicada (B1…T2) |
| R12 habilitar «solicitar paz y salvo» | E2 `puedeSolicitarPazYSalvo` | OK. Hay que confirmar que solo sea true en PC6 |
| R13 datos del Estado de Cuenta | E2 obligaciones | OK (lo arma el backend) |
| R14 (1)–(4) consecuencias y desistir sin PQR | Solo app | El texto de consecuencias no viene del API (estático o FALTA) |
| R14 (5) preguntas | E4 | OK. No valida el máximo de 3 |
| R14 (6)–(7) PQR y SAC | E5 | OK en la radicación |
| R14 (8), R15 retención, desistir o confirmar, cupo $0 | **FALTA** para la app: es backoffice/CRM. La app solo lo ve en E2 `cancelacionPendiente` y en E6 | Falta desistir desde la app después de radicar (P7) |
| R16 | — | Pendiente de negocio |
| R18 trazabilidad | E3/E5 registran; E6 la expone | No se expone el «resultado del envío» por separado (`enviado` solo en E3) |
| R19 correo registrado | E3 `emailEnmascarado` | Solo llega **después** de solicitar. La variante A lo necesita antes (FALTA en E2) |
| R20 mensaje 48 h | E3 `mensaje` | OK si el backend lo trae. Si no, va literal en la app |
| ya solicitado (P8) | E3 409 | No hay forma de saberlo **antes** de tocar el botón (FALTA en E1/E2) |
| cancelación pendiente | E2 `cancelacionPendiente` | OK |
| vacío | E1 `[]` | OK |

---

## D. Endpoints o campos que faltan

1. **Solicitud en curso en E2 (y un badge en E1).**
   - Por qué: el estado «ya en camino» (P8) y evitar el 409 como única señal.
   - Propuesta en E2: `"solicitudEnCurso": { "idSolicitud": 812, "numeroSolicitud": "CC-2026-000812", "fecha": "2026-11-25T10:02:00Z", "tipoDocumento": 3, "estado": "PENDIENTE_ENVIO", "estadoDescripcion": "En preparación" } | null`.
   - En E1, por empresa: `"solicitudEnCurso": true, "cancelacionPendiente": false`.
2. **Correo destino en E2.**
   - Por qué: la variante A promete el destino antes de enviar.
   - Propuesta: `"emailEnmascarado": "l***@gmail.com"` y `"tieneEmail": true`. Si no hay correo registrado, la solicitud debería bloquearse con un mensaje, y hoy no hay código para eso.
3. **Catálogo y regla de `tipoDocumento`.**
   - Por qué: E2 muestra `tipoDocumento: null`, que parece string, y E3/E6 lo traen como `int`. Hay que unificarlo.
   - Propuesta: `"tipoDocumento": 1` con el enum `1=ESTADO_CUENTA, 2=CONSTANCIA_CESION, 3=PAZ_Y_SALVO, 4=ESTADO_CUENTA_NOTA_CESION`, más `"documento": "Paz y Salvo de POR CUOTAS"` (etiqueta) y `"regla": "PC6"` para trazabilidad y QA.
   - Opcional: `GET /api/CertificadosCartera/TiposDocumento` → `[{ "id":1, "codigo":"ESTADO_CUENTA", "nombre":"Certificado de Estado de Cuenta" }]`.
4. **Empresa de origen de la cartera cedida.**
   - Por qué: R4 y P10. En la vista TuAval no se sabe de dónde viene la obligación, y en Baguer/PC se pide «pendiente en TuAval».
   - Propuesta en `obligaciones[]`: `"empresaOrigen": "BAGUER" | "POR CUOTAS" | null` y `"saldoTuAval": 356400`.
5. **Datos de la empresa en E1.**
   - Por qué: el mockup muestra NIT y nombre, y en el ejemplo `codigo` y `nombre` vienen en null.
   - Propuesta: `{ "empresa": 2, "codigo": "PORCUOTAS", "nombre": "POR CUOTAS S.A.S.", "nit": "901.xxx.xxx-x" }`. Además, aclarar si `{empresa}` en la ruta es el `empresa:int` o el `codigo:string`, porque E1 da int y E2 pide string.
6. **Desistir de la cancelación ya radicada** (si negocio lo permite, P7).
   - Por qué: R15 permite desistir, pero solo por SAC.
   - Propuesta: `POST /api/CertificadosCartera/{nit}/CancelacionCupo/{idSolicitud}/Desistir`, con body `{ "motivo": "Decidí conservar el cupo" }` y respuesta `{ "idSolicitud": 901, "numeroPqr": 4411, "estado": "DESISTIDA", "estadoDescripcion": "Conservas tu cupo", "mensaje": "..." }`. Si no se permite, se deja explícito y la app solo informa «un asesor te contactará».
7. **Texto de consecuencias de cancelar** (R14-2). Opcional.
   - Por qué: negocio debe validarlo y evita un release de la app para cambiarlo.
   - Propuesta: incluirlo en E4 → `{ "consecuencias": "Al cancelar tu cupo…", "preguntas": [...] }`, o dejarlo estático en la app.
8. **Contrato de errores.**
   - Por qué: los 400/404/409 son `text/plain` sin código, y la app necesita distinguir «ya solicitado», «sin correo», «sin obligaciones» y «cancelación ya pendiente».
   - Propuesta: `application/json` `{ "codigo": "SOLICITUD_EN_CURSO", "mensaje": "Ya tienes una solicitud en camino para esta empresa." }`.
9. **Autenticación y proxy** (no es un endpoint, pero falta).
   - Por qué: el `nit` va en la ruta de un host público sin auth documentada, lo que deja un riesgo de IDOR. Además, AQ-007.6 ya usa el patrón de backend v2 como proxy.
   - Propuesta: que la app llame `GET /v2/certificados/empresas`, `GET /v2/certificados/empresas/{empresa}`, `POST /v2/certificados/empresas/{empresa}/solicitar`, `GET /v2/certificados/cancelacion/preguntas`, `POST /v2/certificados/cancelacion` y `GET /v2/certificados/solicitudes` en el api propio con el token del cliente. El backend resuelve el `nit` desde la sesión y llama a apibaguer.
10. **Sincronía del envío.** E3 trae `enviado: bool`. Hay que aclarar si significa «encolado» o «correo enviado». Con 48 h debería ser `estado: "EN_COLA"` y `enviado: false`, y E6 debería reflejar luego `ENVIADO` / `FALLO_ENVIO`.

---

## E. Decisiones previas y preguntas abiertas

**Decisiones**
- **D1** AQ-017 reemplaza el certificado único de AQ-007.6. **Sigue valiendo**, pero AQ-007.6 (con la ruta `/mas/paz-y-salvo` y el proxy `/v2/paz-y-salvo`) se retira o reapunta.
- **D2** La cancelación del cupo de Por Cuotas entra en el alcance. **Sigue valiendo**, y E4/E5 ya existen.
- **D3** El usuario elige la empresa y el sistema detecta el documento. **Vale**: es exactamente el flujo elegido. Ojo con que el arquitecto dice «comercios» (ver F1).
- **D4** Plazo de 48 h. **Vale**.
- **D5** Solo la app, sin CRM. **Vale**. Aun así, la retención y el cierre de la PQR (R15) dependen de que exista algo en CRM o backoffice.
- **D6** Variantes A/B y visibilidad del ítem. **Sigue abierta**. La variante A necesita los campos de D.1 y D.2.
- **D7** Nada se commitea. **Vale** como instrucción de proceso.

**Preguntas que siguen abiertas**
- **P1** Mapa comercio → empresa y NIT de Por Cuotas. **Parcialmente resuelta por el API**: E1 da empresas y E2 da `comercio` por obligación. Falta confirmar que el API la resuelve.
- **P2** Obligaciones históricas, incluidas las pagadas. Probablemente la cubren E1 y E2 (`tuvoObligaciones`), pero hay que **verificarlo con datos reales**.
- **P3** Dónde está la cesión a TuAval y su origen. Hay `cedidaATuAval`/`fechaCesion`, pero **falta el origen**.
- **P4** Qué es «cupo activo». **Abierta**: `estadoCupo` es un string sin catálogo.
- **P5** Las 3 preguntas de cancelación. Las sirve E4, pero el **contenido lo define negocio**.
- **P6** Tipo de PQR, estados, quién cierra y qué evento pone el cupo en $0. **Abierta**.
- **P7** Retención SAC: qué ve el cliente y si puede desistir después de radicar. **Abierta** (D.6).
- **P8** Una solicitud por empresa o una en total, y si se puede repetir en 48 h. **Abierta**: el 409 existe, pero no su regla.
- **P9** TuAval como afianzadora. Resuelta; falta corregir el documento interno.
- **P10** Si la cartera de Baguer pasó a TuAval, ¿se listan ambas empresas? **Abierta**: depende de E1.
- **P11** Quién genera y firma los documentos y mantiene las plantillas. **Abierta** (backend).
- **P12** Error si el CRM no responde: ¿mensaje o contacto con SAC? **Abierta**: hay 502/504 en todos los endpoints.

---

## F. Contradicciones

1. **«Comercios» vs «empresas».** El arquitecto dice «se le listan los comercios (empresas)». El PDF y E1 listan **empresas** (BAGUER, POR CUOTAS, TUAVAL), y el *comercio* (Stirpe, DYS…) es solo un campo de cada obligación en E2. Si la UI debe listar comercios, el API no lo soporta: E3 solicita por empresa, no por comercio. Hay que decidir.
2. **Plazo y sincronía.** El PDF pide 48 h. E3 trae `enviado: true`, lo que sugiere envío inmediato, y AQ-007.6 prometía «en unos minutos». D4 fija 48 h, pero falta definir qué significa `enviado`.
3. **Tipo del identificador de empresa.** E1 da `empresa: int`. E2 y E3 piden `{empresa}` como string. Además, `tipoDocumento` aparece como `null` (sin tipo) en E2 y como `int` en E3/E6.
4. **Fuentes de datos.** El brainstorming (§2, incógnita 1) dice que no existen el mapeo comercio → empresa, el histórico, la cesión ni el cupo activo. El README muestra que apibaguer ya los expone (`tuvoObligaciones`, `cedidaATuAval`, `estadoCupo`, `comercio`). El brainstorming quedó **desactualizado**, y las incógnitas pasan de «no existe» a «verificar la semántica».
5. **Cancelación sin empresa.** E5 `/{nit}/CancelacionCupo` no lleva `{empresa}`. El PDF la restringe a POR CUOTAS, así que el API la asume implícita. Conviene que valide y devuelva 409/400 fuera de PC6.
6. **Desistir después de radicar.** El PDF (R15) lo permite vía SAC. El README no tiene endpoint, y el mockup (P7) lo deja abierto.
7. **Cuándo se conoce el correo.** El PDF exige informar el envío al correo registrado. El README solo da `emailEnmascarado` tras solicitar, y la variante A del mockup lo muestra antes.
8. **Número de páginas.** El brainstorming dice «18 págs» y la P11 cita las plantillas en «págs. 9–17». El texto extraído da ~17 páginas, con las plantillas desde la pág. 6. Es menor, pero las citas de página del mockup pueden no cuadrar.
9. **Seguridad.** El README expone `nit` en la ruta de un host público sin auth. El patrón vigente (AQ-007.6) es el proxy por el backend v2 con token.
10. **Deuda.** AQ-007.6 cortaba con el código 1300 («con deuda + comercios»). El PDF no bloquea: con deuda emite el Estado de Cuenta. La app no debe reutilizar el bloqueo.
