# Ficha de Requerimiento: PBX-001

**Título:** Estadística Recaudo: agregar la vista PBX con el informe de llamadas de cobranza
**Fecha:** 2026-11-13
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

El informe de llamadas de cobranza (pestaña PBX del informe de Cartera) solo existe en la app legacy. Se lleva a la app Flutter como una vista nueva de Estadística Recaudo, a la que se llega desde un menú flotante igual al de Gastos. La vista muestra las colas, las llamadas IVR y, para un rango de fechas, el resultado de las llamadas por cola (Jurídico, Ordinaria, Sin cola) y las opciones que eligen los clientes en el menú telefónico. Si el servidor de voz no responde, se muestra un aviso con «Reintentar».

## Tarjeta principal en el tracker

**Título:** PBX-001 — Estadística Recaudo: agregar la vista PBX con el informe de llamadas de cobranza
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Informe de llamadas desde el servidor de voz

**Descripción:** Un usuario autenticado consulta el informe PBX de un rango de fechas y recibe en JSON las colas de la central, la troncal, el informe de llamadas por cola y el flujo del menú telefónico, con los datos del servidor de voz. Si el servidor de voz no responde en 120 segundos o el informe llega vacío, recibe un 504 con un mensaje claro en lugar de una respuesta rota.

**Checklist:**
- [ ] [B] Task 1: Endpoint del informe PBX en ConnectionAPI

**Resp.:** Back:

---

### Subtarea 2: Menú Recaudo / PBX en Estadística Recaudo

**Descripción:** En Estadística Recaudo aparece un ícono de menú en la barra superior que abre el menú flotante de Gastos con las opciones Recaudo y PBX, con la opción activa resaltada. Recaudo muestra la pantalla de hoy sin cambios y PBX muestra por ahora una vista vacía.

**Checklist:**
- [ ] [F] Task 2: Menú flotante Recaudo / PBX en Estadística Recaudo

**Resp.:** Front:

---

### Subtarea 3: Vista PBX con el informe de llamadas

**Descripción:** Al elegir PBX en Estadística Recaudo, la persona ve las colas, las llamadas IVR, el filtro de fechas en hoy a hoy y el informe y flujo de llamadas de ese rango. Puede cambiar el rango o deslizar para volver a consultar, y ve un estado de carga mientras el servidor de voz responde, un aviso con «Reintentar» si no responde y un mensaje si no hay llamadas.

**Checklist:**
- [ ] [F] Task 3: Vista PBX con el informe de llamadas

**Resp.:** Front:

---

### Subtarea 4: Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración: menú, vista Recaudo sin cambios, vista PBX con datos, cambio de rango, carga, error con «Reintentar» y vacío.

**Documento:** el contenido de `docs/requirements/PBX-001/qa.md` (lo genera `/qa PBX-001`).
