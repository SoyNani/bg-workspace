# Ficha de Requerimiento: MH-001

**Título:** Malla horaria: crear un tipo de horario de diciembre sin día de descanso y marcar a los empleados con horas pendientes por compensar
**Fecha:** 2026-11-30
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

En diciembre se necesitan semanas de 7 días con más horas de las que hoy permite la malla horaria, y saber después quién trabajó horas de más para compensarlas en enero o liquidarlas. Se crea un tipo de horario con la casilla «Horario de diciembre»: sin descanso, con tope de jornada + extras + 8 h, y las horas de más se muestran como pendientes por compensar, no como extras. Al aprobar la malla y bajarla al CRM, el empleado queda marcado «Pendiente por compensatorio».

## Tarjeta principal en el tracker

**Título:** MH-001 — Malla horaria: crear un tipo de horario de diciembre sin día de descanso y marcar a los empleados con horas pendientes por compensar
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Crear tipo de horario de diciembre

**Descripción:** El Jefe Inmediato marca «Horario de diciembre» al crear un tipo: se apagan Horario especial y Festivos, los 7 días quedan laborales y el total se acepta entre la jornada y jornada + extras + 8. El tipo queda guardado con su bandera y pendiente de aprobación, y el formulario muestra el chip «Diciembre · N h pendientes».

**Checklist:**
- [ ] [B] Task 1: Crear tipo de horario de diciembre (columna, procedimientos y servicio)
- [ ] [F] Task 1: Crear tipo de horario de diciembre (casilla, reglas y chip)

**Resp.:** Full-stack:

---

### Subtarea 2: Chip de diciembre en aprobación de tipos

**Descripción:** El Jefe Superior y el Jefe de Área ven, en Aprobaciones y en Consultar tipos, el chip cerrado «Diciembre · N h pendientes» en los tipos de diciembre, y las horas extras de esos tipos ya no incluyen las pendientes.

**Checklist:**
- [ ] [B] Task 2: Chip de diciembre en aprobación y consulta de tipos (consultas)
- [ ] [F] Task 2: Chip de diciembre en aprobación y consulta de tipos (tarjetas)

**Resp.:** Full-stack:

---

### Subtarea 3: Asignar solo en semanas de diciembre

**Descripción:** Al asignar un tipo de diciembre, el selector solo acepta semanas de domingo a sábado con al menos un día en diciembre; una semana inválida muestra el aviso dentro del selector y apaga «Confirmar». El back rechaza esas semanas aunque lleguen por otra vía.

**Checklist:**
- [ ] [B] Task 3: Asignación del tipo de diciembre solo en semanas de diciembre (procedimiento)
- [ ] [F] Task 3: Asignación del tipo de diciembre solo en semanas de diciembre (selector)

**Resp.:** Full-stack:

---

### Subtarea 4: Marcar pendiente por compensatorio

**Descripción:** En la malla que aprueba el Jefe Inmediato, cada empleado con tipo de diciembre muestra el chip con sus horas pendientes, y antes de aprobar aparece una confirmación que los nombra. Cuando la malla baja bien al CRM, cada uno queda registrado como «Pendiente por compensatorio», sin día de descanso generado; si falla, no queda marca.

**Checklist:**
- [ ] [B] Task 4: Marca «Pendiente por compensatorio» al aprobar la malla (tabla y procedimiento)
- [ ] [F] Task 4: Marca «Pendiente por compensatorio» al aprobar la malla (confirmación y chip)

**Resp.:** Full-stack:

---

### Subtarea 5: Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración y que los tipos normales no cambian.

**Documento:** el contenido de `docs/requirements/MH-001/qa.md` (lo genera `/qa MH-001`).
