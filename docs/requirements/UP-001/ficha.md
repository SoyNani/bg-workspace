# Ficha de Requerimiento: UP-001

**Título:** Gestión de permisos: que el jefe inmediato pueda adjuntar el soporte después a un permiso de un empleado
**Fecha:** 2026-11-11
**Solicitado por:** arquitecto (Laura Lopez)
**Estado:** Pendiente

## Descripción del Requisito

Cuando el soporte de un permiso (por ejemplo, la constancia de una cita médica) llega después de creado el permiso, hoy la app no permite adjuntarlo. Gestión de permisos agrega, solo para el jefe inmediato, una pestaña «Soportes»: busca al empleado por NIT, ve su historial y adjunta el soporte a los permisos que lo esperan. También puede hacerlo desde la tarjeta de un permiso pendiente sin soporte, y eliminar los soportes que él adjuntó.

## Tarjeta principal en el tracker

**Título:** UP-001 — Gestión de permisos: que el jefe inmediato pueda adjuntar el soporte después a un permiso de un empleado
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Ver soportes pendientes por empleado

**Descripción:** El jefe inmediato ve las pestañas «Por aprobar» y «Soportes»; quien entra solo con `PERM_NOM` no ve pestañas. En «Soportes» busca un empleado por NIT y ve su tarjeta y su historial con «Falta soporte» (con el botón «Adjuntar soporte», aún sin acción) o «Con soporte» (con «Ver soportes», que abre la hoja que ya existe), y los estados de carga, NIT no encontrado, sin permisos y error.

**Checklist:**
- [ ] [F] Task 1: Pestaña «Soportes» con búsqueda por NIT e historial

**Resp.:** Front:

---

### Subtarea 2: Adjuntar soporte desde el historial

**Descripción:** En el historial, «Adjuntar soporte» abre una hoja con el permiso, el archivo (foto de cámara, galería o PDF de hasta 5 MB) y una descripción opcional. Al confirmar se envía como soporte posterior; con éxito sale el aviso y el permiso pasa a «Soporte enviado» con «Ver soportes»; con error sale el mensaje del sistema y la hoja conserva lo escrito.

**Checklist:**
- [ ] [F] Task 2: Adjuntar soporte posterior desde el historial

**Resp.:** Front:

---

### Subtarea 3: Adjuntar soporte desde la tarjeta pendiente

**Descripción:** En «Por aprobar», la tarjeta de un permiso sin soporte muestra «Adjuntar soporte» al lado de «Ver soportes», solo para el jefe inmediato. Abre la misma hoja de adjuntar y, al terminar con éxito, la lista se recarga y la tarjeta ya no muestra el botón.

**Checklist:**
- [ ] [F] Task 3: «Adjuntar soporte» en la tarjeta de un permiso pendiente

**Resp.:** Front:

---

### Subtarea 4: Eliminar soporte posterior propio

**Descripción:** En «Ver soportes» abierto desde Gestión de permisos, cada soporte posterior que adjuntó el jefe muestra «Eliminar». Tras confirmar, el soporte sale de la lista y aparece «El soporte fue eliminado.»; si el sistema lo rechaza, se muestra su mensaje y el soporte sigue. Desde el módulo CEO la hoja se ve igual que hoy.

**Checklist:**
- [ ] [F] Task 4: Eliminar un soporte posterior propio desde «Ver soportes»

**Resp.:** Front:

---

### Subtarea 5 (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración: pestañas por perfil, búsqueda e historial, adjuntar desde el historial y desde la tarjeta, eliminar el soporte propio, y que aprobar, rechazar, «Solicitar» y la hoja de soportes de CEO siguen igual.

**Documento:** el contenido de `docs/requirements/UP-001/qa.md` (lo genera `/qa UP-001`).
