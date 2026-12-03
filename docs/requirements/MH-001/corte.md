# Corte · MH-001 · 2026-12-03

Fase cerrada: implementar + auditoría + post-auditoría + re-auditoría 1 (APPROVED, final)
Siguiente: `/qa MH-001` en sesión nueva
Linaje: nace de `dev`.
- `flutter/MobileBaguer`: worktree `worktrees/MH-001/flutter/MobileBaguer`, `feature/MH-001`, HEAD `896d7587`. **Sin push:** el remoto responde «Repository not found» desde el 2026-12-02; `3d303ccb`, `7f873fc6`, `442e04b1`, `a9e22839` y `896d7587` solo están locales.
- `flutter/ConnectionAPI`: fuera de este REQ (D26).

Hecho:
- T1–T5 `[x]`. Auditoría sin P0/P1 (4 P2, 6 P3); post-auditoría `896d7587` cierra los 4 P2 y 2 P3; re-auditoría APPROVED.
- Malla 156/156. Suite: el único rojo es `estilos_test`, por archivos de otros módulos (preexistente).
- Criterio 5 de la spec devuelto a «se rechaza como hoy (tope 54 h)» (el cambio anterior fue un error).

Pasa a `/qa` (NO VERIFICADO):
- R6: pantallas en dispositivo contra el mockup (creación rediseñada, aprobación, malla del JI).
- Todo lo que depende del back de temporada en `connectionapi-dev` (OPS-MH-001-2): criterios 2, 6, 7, 10 y 11.

Para cerrar con el equipo de back (OPS-MH-001-3):
- ~~Nombres de los campos de `parametros`~~ confirmados el 2026-12-03 con la respuesta de producción: `TemporadaMallaDesde` y `TemporadaMallaHasta` (fecha yyyy-MM-dd en `valor`, `contenido` null) y `HorasAdicionalesTemporada`. Temporada configurada: 29 nov 2026 a 2 ene 2027, 8 h.
- Formato de `validar-duplicado` (día 1 = domingo, `HH:mm`) y si responde 0 para tipos normales.
- Forma del mensaje de rechazo de `asignacionesV2` (la app acepta JSON o texto plano).
- El `horasExtra` del payload de aprobar un tipo de temporada (extras sin horas por compensar).

Residuales P3 (no reabren): ver `auditoria.md` §Re-auditoría 1.

Avisos:
- En el worktree, `lib/data/auth/repositories/auth.dart` (`biometry: true`) y `.env` (`API_ENVIRONMENT="prod"`) tienen cambios locales ajenos a MH-001: no se commitean.
- Recuperar el acceso a los remotos para hacer push.

No reabrir:
- D1–D33 y la partición T1–T5.
- «Asignar Malla» solo aprueba si el guardado de asignaciones se confirmó.
- Al modificar, la bandera de temporada no se cambia; un clon fuera de la ventana sale como tipo normal.
