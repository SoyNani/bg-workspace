# Ficha de Requerimiento: SR-001

**Título:** Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter
**Fecha:** 2026-11-09
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

La consulta de proyectos de producción en etapa de corte solo existe en la app legacy (ShowRoom → «PCC Corte»). Se lleva igual a MobileBaguer, como submódulo «PCC Corte» del módulo Producto. Tiene una pestaña de abiertos, que carga al entrar, y una de cerrados por rango de fechas. Usa los mismos procedimientos de la base que legacy, para que las dos apps muestren los mismos datos.

## Tarjeta principal en el tracker

**Título:** SR-001 — Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Ver proyectos abiertos en corte

**Descripción:** En Producto aparece «PCC Corte». Al abrirlo carga la pestaña «Abiertos» con las tarjetas de los proyectos abiertos en corte y el título «Proyectos abiertos en corte (N)», con N igual al total del servidor. Si no hay datos muestra (0) y «No hay proyectos en corte»; si falla, muestra el mensaje y «Reintentar».

**Checklist:**
- [ ] [B] Task 1: endpoint de proyectos abiertos en corte
- [ ] [F] Task 1: pantalla PCC Corte con la pestaña Abiertos

**Resp.:** Full-stack:

---

### Subtarea 2: Ver proyectos cerrados por fechas

**Descripción:** En la pestaña «Cerrados» aparecen «Fecha inicial» y «Fecha final», por defecto hoy y hoy + 30, y el botón «Consultar». El botón lista los proyectos cerrados en corte del rango con el título «Proyectos cerrados en corte (N)». Si la fecha inicial es mayor que la final, muestra «La fecha desde no puede ser mayor a la fecha hasta.» y no consulta.

**Checklist:**
- [ ] [B] Task 2: endpoint de proyectos cerrados por fechas
- [ ] [F] Task 2: pestaña Cerrados con fechas y validación

**Resp.:** Full-stack:

---

### Subtarea 3 (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración.

**Documento:** el contenido de `docs/proyectos/SR-pcc-showroom/requirements/SR-001/qa.md` (lo genera `/qa SR-001`).
