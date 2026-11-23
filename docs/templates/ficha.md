# Ficha de Requerimiento: {ID}

**Título:** {título completo del requerimiento}
**Fecha:** {YYYY-MM-DD}
**Solicitado por:** {persona}
**Estado:** {Pendiente | En curso | Implementado}

## Descripción del Requisito

{Resumen funcional corto del problema y de la solución esperada. Debe poder copiarse fácilmente al tracker o al backlog sin meter detalle técnico excesivo.}

## Tarjeta principal en el tracker

**Título:** {ID} — {título completo del requerimiento}
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: {nombre funcional del bloque}

**Descripción:** {describir el bloque de trabajo en lenguaje funcional}

**Checklist:**
- [ ] [B] Task {n}: {descripción corta de la task de backend}
- [ ] [F] Task {n}: {descripción corta de la task de frontend}

**Resp.:** {Back | Front | Full-stack}:

---

### Subtarea 2: {nombre funcional del bloque}

**Descripción:** {descripción}

**Checklist:**
- [ ] [B] Task {n}: {descripción}
- [ ] [B] Task {n}: {descripción}

**Resp.:** {Back | Front | Full-stack}:

---

### Subtarea 3: {nombre funcional del bloque}

**Descripción:** {descripción}

**Checklist:**
- [ ] [F] Task {n}: {descripción}

**Resp.:** {Back | Front | Full-stack}:

---

### Subtarea QA

**Descripción:** {explicar qué debe validar QA de punta a punta}

**Checklist:**
- [ ] [B] Task {n}: Verificación integral y no-regresión

**Documento:** Copiar contenido de `qa.md` como descripción en el tracker (si aplica).

---

## Notas de uso

- `[B]` = backend
- `[F]` = frontend
- cada subtarea debe mapear claramente a tasks del `plan.md`
- la ficha resume el plan; no lo reemplaza

---

### Subtarea N (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración.

**Documento:** el contenido de `{REQ_PATH}/qa.md` (lo genera `/qa {ID}`).

> Reglas: título de tarjeta y de subtarea en términos simples, corto y accionable (subtarea máximo 60 caracteres). No adornes una idea sencilla con metáforas o frases rebuscadas solo para sonar más elegante.; las tasks del checklist son las mismas del plan, mismo número y mismo título; **Resp.** lo llena el arquitecto.

