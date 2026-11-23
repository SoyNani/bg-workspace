# Ficha de Requerimiento: AC-001-1

**Título:** Logs de inactivación: filtrar por estado de gestión
**Fecha:** 2026-11-18
**Solicitado por:** arquitecto
**Estado:** Pendiente

## Descripción del Requisito

En «Logs de inactivación», RR. HH. ve mezclados los contratos sin gestión y los gestionados por ERP o por la app. A la derecha del buscador se agrega un ícono que abre la hoja «Estado de gestión», con Todos, Sin gestión, ERP y APP y el número de registros de cada uno. Al elegir uno, la lista se filtra junto con la búsqueda. Subtarea de AC-001.

## Tarjeta principal en el tracker

**Título:** AC-001-1 — Logs de inactivación: filtrar por estado de gestión (subtarea de AC-001)
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Filtro por estado de gestión

**Descripción:** A la derecha del buscador de «Logs de inactivación» hay un ícono que abre la hoja «Estado de gestión», con Todos, Sin gestión, ERP y APP y el número de registros de cada uno. Al elegir un estado, la lista se filtra junto con la búsqueda y el ícono queda verde lima con un punto. El filtro se mantiene al recargar, y el ícono se ve apagado mientras carga, sin registros o con error.

**Checklist:**
- [ ] [F] Task 1: Filtro por estado de gestión en «Logs de inactivación»

**Resp.:** Front:

---

### Subtarea 2 (siempre la última): Validación QA

**Descripción:** Verificar con datos reales que los conteos y el filtro coinciden con lo que devuelve `estadoGestion`, junto con la búsqueda y el cambio de fechas.

**Documento:** el contenido de `docs/requirements/AC-001-1/qa.md` (lo genera `/qa AC-001-1`).
