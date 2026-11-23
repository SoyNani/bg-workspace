---
description: Auditoría de entrega — verifica implementación contra spec y plan
argument-hint: <ID> [--revisor <modelo>] [--completo]
---
# Auditoría

Rol: **Auditor**. No modifica código. Lee y ejecuta `docs/metodologia/flujos/auditoria.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}` y, si el harness lo expone, `--revisor {modelo}` (subagentes en ese modelo; el consolidador no cambia) y `--completo` (fuerza panel R1–R5). Extraer flags **antes** de resolver el ID.

Tren: si la base no está desplegada, `git pull` de la base antes de auditar y reportar lo que entró. Motor: para R1 y R2, llama la herramienta Skill con `code-review` (dos ejes en subagentes: estándares del repo y fidelidad a la spec); el consolidador re-ejecuta tests y queries igual, no acepta el “passed” del subagente.

Si esta sesión ejecutó `/implementar` del mismo ID: decirlo en la primera línea y recomendar sesión nueva; luego continuar declarando el sesgo.

Al terminar: `corte.md`, fila del roadmap si aplica, commit de `docs/`, «Siguiente: `/post-auditoria {ID}` o `/qa {ID}` en sesión nueva».
