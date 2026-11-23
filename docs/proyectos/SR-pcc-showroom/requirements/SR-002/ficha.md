# Ficha de Requerimiento: SR-002

**Título:** Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter
**Fecha:** 2026-11-09
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

La consulta de órdenes de producción pendientes de cierre solo existe en la app legacy (ShowRoom → «PCC Op por Cerrar»), como una página web dentro de la app. Se lleva a MobileBaguer como submódulo nativo «PCC Op por Cerrar» del módulo Producto. Tiene filtros de fechas, marca, género y tipo de prenda, una pestaña con las tarjetas de las OP y otra con el resumen. Usa los mismos procedimientos de la base que legacy.

## Tarjeta principal en el tracker

**Título:** SR-002 — Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Selector con búsqueda compartido y error configurable

**Descripción:** El selector con búsqueda en bottom sheet de Cierres OP pasa a ser un widget compartido, y Cierres OP lo sigue usando sin cambios visibles. La vista de error de PCC Corte recibe el título por parámetro y PCC Corte sigue mostrando «Error al cargar proyectos».

**Checklist:**
- [ ] [F] Task 1: prefactor del selector con búsqueda y de la vista de error

**Resp.:** Front:

---

### Subtarea 2: Consultar las OP por cerrar

**Descripción:** En Producto aparece «PCC Op por Cerrar». La pantalla abre con fechas de hoy − 1 año a hoy y los filtros en «Todas», sin consultar. Al tocar «Consultar», los filtros se pliegan en «N OP encontradas» y la pestaña «OP» muestra una tarjeta por OP como en legacy. Si la fecha inicial es mayor, muestra «La fecha inicial no debe ser menor.». Hay estados de carga, vacío y error con «Reintentar».

**Checklist:**
- [ ] [B] Task 2: endpoint de OP por cerrar con filtros
- [ ] [F] Task 2: pantalla PCC Op por Cerrar con filtros plegables y pestaña OP

**Resp.:** Full-stack:

---

### Subtarea 3: Ver el resumen

**Descripción:** La misma consulta trae ahora el resumen. La pestaña «Resumen» muestra la tabla con Marca, Tipo prenda, Unid. prod. y Ref. tal como llega del servidor, sin totales y con las columnas del mockup.

**Checklist:**
- [ ] [B] Task 3: resumen en el endpoint de OP por cerrar
- [ ] [F] Task 3: pestaña Resumen

**Resp.:** Full-stack:

---

### Subtarea 4 (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración.

**Documento:** el contenido de `docs/proyectos/SR-pcc-showroom/requirements/SR-002/qa.md` (lo genera `/qa SR-002`).
