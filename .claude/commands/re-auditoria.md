---
description: Re-auditoría final — verifica las correcciones, las rondas que hagan falta
argument-hint: <ID>
---
# Re-auditoría

Rol: **Auditor**. No modifica código. No reabre el diseño. Lee y ejecuta `docs/metodologia/flujos/re-auditoria.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}`. Precondición: correcciones de `/post-auditoria` ya aplicadas.

Mandato estrecho: solo lo que la ronda anterior dejó abierto (P0/P1 + P2 marcados) más las regresiones que introdujeron las correcciones de esta ronda. Hallazgos nuevos del código original quedan como residuales, salvo P0. Sin tope de rondas: se repite hasta `APPROVED`, cada ronda numerada («Re-auditoría 1», «Re-auditoría 2», …). Si un mismo P0/P1 sigue abierto después de dos rondas, decirlo en la primera línea con la causa aparente y una salida recomendada. NUNCA aprobar con P0 o P1 abierto.

Al terminar: `corte.md`, fila del roadmap si aplica, commit de `docs/`, «Siguiente: `/post-auditoria {ID}` en sesión nueva» si sigue `CHANGES_REQUESTED`, o «Siguiente: `/qa {ID}` en sesión nueva» si `APPROVED`.
