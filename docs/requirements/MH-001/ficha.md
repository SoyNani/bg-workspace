# Ficha de Requerimiento: MH-001

**Título:** Malla horaria: crear un tipo de horario de temporada sin día de descanso y mostrar las horas por compensar aparte de las extras
**Fecha:** 2026-11-30 (revisada 2026-12-03)
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

En diciembre se necesitan semanas de 7 días con más horas de las que hoy permite la malla horaria, y saber después quién trabajó horas de más para compensarlas en enero o liquidarlas. En la app se crea un tipo con la opción «Horario de temporada»: sin descanso, con tope de jornada + extras + las horas adicionales que configura el back, y las horas de más se muestran como horas por compensar, no como extras. El modal de creación se rediseña. El back (otro equipo) guarda la bandera `esTemporada`, devuelve `horasCompensar` y rechaza asignar fuera de las fechas de temporada.

## Tarjeta principal en el tracker

**Título:** MH-001 — Malla horaria: crear un tipo de horario de temporada sin día de descanso y mostrar las horas por compensar aparte de las extras
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Tipo de temporada: bandera, parámetros, reglas y duplicados

**Descripción:** La app lee los parámetros de temporada, decide si la opción «Horario de temporada» está disponible hoy, aplica el tope jornada + extras + horas adicionales y calcula las horas por compensar. Al crear, envía `esTemporada` y valida duplicados con la misma bandera.

**Checklist:**
- [ ] [F] Task 1: Tipo de temporada: bandera, parámetros, reglas y duplicados

**Resp.:** Front:

---

### Subtarea 2: Rediseño del modal de creación

**Descripción:** El modal «Tipo de horario» queda con Información, Tipo, resumen de horas pegado arriba al hacer scroll y Semana con los días en lista desplegable.

**Checklist:**
- [ ] [F] Task 2: Rediseño del modal de creación

**Resp.:** Front:

---

### Subtarea 3: Chip de temporada en aprobación y consulta de tipos

**Descripción:** El Jefe Superior y el Jefe de Área ven el chip «Temporada · N h por compensar» con las horas del API, y las extras no incluyen esas horas.

**Checklist:**
- [ ] [F] Task 3: Chip de temporada en aprobación y consulta de tipos

**Resp.:** Front:

---

### Subtarea 4: Asignación con el motivo del rechazo del API

**Descripción:** Cuando el API rechaza una asignación de un tipo de temporada fuera de fechas, la app muestra el mensaje del API.

**Checklist:**
- [ ] [F] Task 4: Asignación con el motivo del rechazo del API

**Resp.:** Front:

---

### Subtarea 5: Malla del Jefe Inmediato: chip y aviso de temporada

**Descripción:** Cada empleado con tipo de temporada muestra el chip con sus horas por compensar, y antes de «Aprobar Malla» un aviso los nombra.

**Checklist:**
- [ ] [F] Task 5: Malla del Jefe Inmediato: chip y aviso de temporada

**Resp.:** Front:

---

### Subtarea 6: Validación QA

**Descripción:** Verificar que todos los flujos funcionan con el back de temporada y que los tipos normales no cambian.

**Documento:** el contenido de `docs/requirements/MH-001/qa.md` (lo genera `/qa MH-001`).
