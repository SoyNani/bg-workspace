# Ficha de Requerimiento: AQ-017

**Título:** Certificados y paz y salvo: el cliente pide desde la app el certificado de cada comercio donde tuvo crédito
**Fecha:** 2026-11-26
**Solicitado por:** Laura L
**Estado:** Pendiente

## Descripción del Requisito

Hoy la app QUAC v2 solo ofrece el «Certificado de paz y salvo» sin elegir comercio, y solo lo ve el cliente sin deuda. En el menú Más se agrega la opción «Certificados y paz y salvo». Esa opción lista los comercios del cliente; al tocar uno, el cliente ve sus obligaciones y pide el certificado. El sistema decide el documento y se lo envía al correo registrado en 48 horas. La pantalla actual de paz y salvo sigue igual.

## Tarjeta principal en el tracker

**Título:** AQ-017 — Certificados y paz y salvo: el cliente pide desde la app el certificado de cada comercio donde tuvo crédito
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Opción del menú y lista de comercios

**Descripción:** Con la clave nueva publicada en el menú Más, el cliente toca «Certificados y paz y salvo» y ve la lista de comercios que devuelve el servicio, cada uno con su ícono en círculo lavanda y su nombre. Ve el esqueleto mientras carga, el estado «sin historial» si la lista llega vacía y el estado de error con «Reintentar» si no hay conexión o el servicio falla; un 401 del servicio muestra el error sin cerrar la sesión.

**Checklist:**
- [ ] [F] Task 1: Opción del menú y lista de comercios

**Resp.:**

---

### Subtarea 2: Detalle del comercio con sus obligaciones

**Descripción:** Al tocar un comercio, el cliente ve sus obligaciones con número, comercio, valor del cupo, saldo, estado de cartera y estado del cupo tal como los devuelve el servicio, la marca «Transferida a TUAVAL S.A.S.» en las cedidas y el botón «Solicitar certificado». Mientras carga ve el esqueleto y, si el servicio falla, el estado de error con «Reintentar».

**Checklist:**
- [ ] [F] Task 2: Detalle del comercio con sus obligaciones

**Resp.:**

---

### Subtarea 3: Solicitar certificado y ver el resultado

**Descripción:** En el detalle, «Solicitar certificado» pasa a «Enviando solicitud», no se puede tocar dos veces y envía una sola solicitud para ese comercio. Si el servicio la recibe, el cliente ve la confirmación con el correo enmascarado y el plazo de 48 horas; si la rechaza (400), ve el texto del servicio como aviso y el botón sigue activo; si falla (502, 401 o sin conexión), ve el estado de falla con «Reintentar» y la línea de atención de ese comercio, sin perder la sesión.

**Checklist:**
- [ ] [F] Task 3: Solicitar certificado: confirmación, aviso de rechazo y falla con línea de atención

**Resp.:**

---

### Subtarea 4: Aviso de cancelación de cupo POR CUOTAS

**Descripción:** Cuando el servicio indica que el cliente de POR CUOTAS tiene cupo activo y sin saldo, al solicitar ve, además de la confirmación, el aviso de que la cancelación del cupo y el paz y salvo se piden a servicio al cliente de POR CUOTAS: (607) 7000 225, contacto@quac.com.co. Bloqueada hasta que backend confirme el dato que identifica este caso (spec §8 punto 7).

**Checklist:**
- [ ] [F] Task 4: Aviso de cancelación de cupo para POR CUOTAS con cupo activo y sin saldo

**Resp.:**

---

### Subtarea 5: Validación QA

**Descripción:** Verificar de punta a punta la opción del menú, la lista, el detalle, la solicitud con sus avisos y fallas, que un 401 no cierre la sesión y que la pantalla de paz y salvo de AQ-007.6 siga igual.

**Checklist:**
- [ ] [F] Verificación integral y no-regresión

**Documento:** el contenido de `docs/proyectos/AQ-app-quac-v2/requirements/AQ-017/qa.md` (lo genera `/qa AQ-017`).

**Resp.:**
