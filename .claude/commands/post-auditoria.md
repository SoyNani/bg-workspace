---
description: Post-auditoría — corrige los hallazgos de auditoria.md
argument-hint: <ID>
---
# Post-auditoría

Rol: **Ejecutor**. No reabre el brainstorming ni cambia el alcance. Lee y ejecuta `docs/metodologia/flujos/post-auditoria.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}`. Precondición: `{REQ_PATH}/auditoria.md` con `CHANGES_REQUESTED`.

Corrige todos los P0/P1, los P2 que el arquitecto marcó (o el «máximo 3 recomendados» si dijo «corrige lo recomendado»), y P3 solo si el fix es de una línea. Lo que no aplica se justifica con evidencia, no se ignora. Task por hallazgo en `plan.md` sección «Correcciones de auditoría», con prueba por hallazgo (preferible mutación: revertir y ver el test rojo). Mapeo Hallazgo → Cambio → Archivo(s) → Evidencia en `auditoria.md`. Commit por hallazgo (o bloque), push de la misma rama al cerrar.

Al terminar: `corte.md`, fila del roadmap si aplica, commit de `docs/`, «Siguiente: `/re-auditoria {ID}` en sesión nueva».
