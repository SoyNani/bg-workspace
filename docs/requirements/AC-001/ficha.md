# Ficha de Requerimiento: AC-001

**Título:** Activación de contratos: agregar un menú con Historial y Logs de inactivación, y mostrar Logs solo a quien tenga ACT_LOG
**Fecha:** 2026-11-17
**Solicitado por:** arquitecto
**Estado:** Pendiente

## Descripción del Requisito

RR. HH. no puede ver en la app qué contratos se inactivaron en un periodo. En Activación de Contratos, el ícono de reloj se cambia por un menú como el de Gastos, con «Historial» para todos y «Logs» solo para quien tenga el permiso `ACT_LOG`. Logs muestra los contratos inactivados de los últimos 30 días, con filtro de fechas y búsqueda.

## Tarjeta principal en el tracker

**Título:** AC-001 — Activación de contratos: agregar un menú con Historial y Logs de inactivación, y mostrar Logs solo a quien tenga ACT_LOG
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Vista de logs de inactivación

**Descripción:** La app consulta los logs de inactivación por rango de fechas y los muestra en la vista «Logs de inactivación». Abre con los últimos 30 días y tiene filtro Desde/Hasta, ↻, búsqueda local, contador, tarjetas de solo lectura y estados de carga, vacío, sin resultados y error.

**Checklist:**
- [ ] [F] Task 1: Vista «Logs de inactivación» de punta a punta

**Resp.:** Front:

---

### Subtarea 2: Menú con Historial y Logs según permiso

**Descripción:** En Activación de Contratos, el reloj de la barra se cambia por un ícono ☰ que abre un menú igual al de Gastos, con «Historial» para todos y «Logs» solo para quien tiene el permiso `ACT_LOG`. Cada opción abre su vista, y ✕, tocar fuera o el botón atrás cierran el menú.

**Checklist:**
- [ ] [F] Task 2: Menú ☰ con Historial y Logs según ACT_LOG

**Resp.:** Front:

---

### Subtarea 3 (siempre la última): Validación QA

**Descripción:** Verificar con un usuario con `ACT_LOG` y otro sin él que el menú, el Historial y la vista de Logs funcionan después de la integración. Antes, dar de alta `ACT_LOG` (OPS-AC-001-1).

**Documento:** el contenido de `docs/requirements/AC-001/qa.md` (lo genera `/qa AC-001`).
