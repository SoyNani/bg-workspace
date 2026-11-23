# Corte · PCC-TRK-001 · 2026-11-12

Fase cerrada: fix
Siguiente: el arquitecto valida el ajuste; si cambió lo que el developer prueba, `/qa PCC-TRK-001` en sesión nueva
Linaje: nace de `dev` (`flutter/MobileBaguer`) · Worktree: `worktrees/PCC-TRK-001/flutter/MobileBaguer` · HEAD: `f2338b1c`

Aprobado en esta sesión: corregir en la app; `comentario` = estado; usar el `idAprobacion` pendiente (de «Costos pendientes» o buscado por proyecto), no `estadoAprobacion.first`
Hecho: payload con `idProyecto` y `comentario` (`154851f8`); aprobación con el ID pendiente correcto (`088cc395`). Tests 6/6 en verde. Push de `fix/PCC-TRK-001`.

Bloqueo: Ninguno
Pendiente inmediato: abrir el proyecto 52293 desde «Costos pendientes» y aprobar; en el log, `idAprobacion` debe ser distinto de 20282, la respuesta no debe ser «Operación completada» y, al recargar, `aprobadoGerencia` debe dejar de ser «No». Luego, PR `fix/PCC-TRK-001` → `dev`.

No reabrir: la causa es el contrato de `ee136cb`, no los datos del proyecto; la API no se toca. Lo fuera de alcance (motivo de rechazo descartado, handler duplicado en la API, `procesarControlCierre` sin uso) está listado en `plan.md`.
