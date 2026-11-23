---
description: Iniciar REQ (entrevista → spec aprobada); propone roadmap si son varios
argument-hint: <ID> [idea | ruta a docs/ideas/x.md]
---
# Iniciar

Rol: **Orquestador**. Lee y ejecuta `docs/metodologia/flujos/iniciar.md` (convenciones: `_convenciones.md`; plantillas en `docs/templates/`).

`$ARGUMENTS` = `{ID} {idea}`, `{ID} ruta`, o solo `{ID}` si ya hay `brainstorming.md`. Sin ID: preguntar.

Motor: antes de la primera ronda de la entrevista, llama la herramienta Skill dos veces, con `grilling` y con `domain-modeling`, y aplícalas dentro del contrato. Para la spec, llama la herramienta Skill con `to-spec`: escribe en `{REQ_PATH}/spec.md`, sin publicar a ningún tracker. Preguntas por `AskUserQuestion`: lotes de 2–4, recomendación primera y marcada; decisión técnica lleva antes un párrafo y un caso con cifras. Los hechos los busca un subagente, no se le preguntan al arquitecto. No preguntar lo que una D# o una regla ya resuelve.

Presupuesto 150k: revisar el contexto al cerrar cada ronda. Si son varios REQ, salida de partición del contrato.

No escribir código. No lanzar `/planear`. Al terminar: `corte.md`, commit de `docs/`, «Siguiente: `/planear {ID}` en sesión nueva».
