# Ficha de Requerimiento: PVP-001

**Título:** PVP: filtrar por estado y buscar en el listado de recepciones
**Fecha:** 2026-12-01
**Solicitado por:** Laura L
**Estado:** Pendiente

## Descripción del Requisito

En la pantalla «Aprobación de PVP» de la app Baguer, el empleado ve todas las recepciones de su bandeja en una sola lista, sin forma de filtrar ni buscar. Se agrega sobre la lista un buscador fijo por proveedor, descripción o factura y un icono que abre un sheet con los estados para listar solo las recepciones de uno. Todo funciona sobre la bandeja ya cargada, sin cambios en el ERP.

## Tarjeta principal en el tracker

**Título:** PVP-001 — PVP: filtrar por estado y buscar en el listado de recepciones
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Grupos de estado y búsqueda sin tildes

**Descripción:** La app agrupa los estados de recepción en 6 grupos para el color y el filtro, y compara textos sin mayúsculas ni tildes.

**Checklist:**
- [ ] [F] Task 1: La app sabe a qué grupo pertenece cada estado de recepción (Costo pendiente, Rechazada o devuelta, Pendiente de aprobación, Aprobada completa, Aprobada, En gestión o borrador, o sin grupo) y el color del badge sale de ese grupo, así que se ve igual que hoy. Además puede comparar textos sin mayúsculas ni tildes, base de la búsqueda.

**Resp.:** Front:

---

### Subtarea 2: Buscar recepciones en PVP

**Descripción:** Campo de búsqueda fijo sobre la lista de recepciones.

**Checklist:**
- [ ] [F] Task 2: Sobre la lista de recepciones hay un campo fijo «Buscar proveedor, descripción o factura» que filtra mientras se escribe, resalta el texto en factura y proveedor y muestra el contador «N de M». Si no queda ninguna, aparece el mensaje de sin resultados con «Limpiar búsqueda y filtro». Al refrescar o cambiar de rol el texto se borra; después de aprobar o rechazar se mantiene.

**Resp.:** Front:

---

### Subtarea 3: Filtrar recepciones por estado

**Descripción:** Icono que abre un sheet con los estados y filtra la lista.

**Checklist:**
- [ ] [F] Task 3: A la derecha del buscador hay un icono que abre un sheet con «Todos» y los 6 estados, cada uno con su cantidad sobre toda la bandeja, aunque sea 0. Al tocar un estado, el sheet se cierra, la lista muestra solo ese estado sumado a la búsqueda, el icono queda marcado y aparece el chip «Mostrando: {estado} ✕». Al refrescar o cambiar de rol el filtro se borra; después de una acción se mantiene.

**Resp.:** Front:

---

### Subtarea 4: Validación QA

**Descripción:** Verificar en un teléfono los criterios de la spec: búsqueda, filtro, la suma de ambos, sin resultados, limpieza al refrescar y cambiar de rol, y que los badges conservan su color.

**Documento:** el contenido de `docs/requirements/PVP-001/qa.md` (lo genera `/qa PVP-001`).
