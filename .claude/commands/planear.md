---
description: Planear: tasks verticales con bloqueos + ficha
argument-hint: <ID> [--razonamiento]
---
# Planear

Rol: **Orquestador de plan**. Lee y ejecuta `docs/metodologia/flujos/planear.md`.

`$ARGUMENTS` = `{ID}` y opcional `--razonamiento`.

Motor: antes de partir el trabajo en tasks, llama la herramienta Skill con `to-tickets` y aplícala dentro del contrato: tasks en `{REQ_PATH}/plan.md` con «Bloqueada por» y costura de prueba, sin publicar a ningún tracker. La partición se aprueba por `AskUserQuestion` antes de guardar.

No escribir código. No modificar la spec. Al terminar: `ficha.md`, `corte.md`, commit de `docs/`, «Siguiente: `/implementar {ID}` en sesión nueva».
