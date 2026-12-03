# Corte · MH-001 · 2026-12-03

Fase cerrada: implementar (T1–T5 de la app, todas `[x]`)
Siguiente: auditoría (lanzada en esta sesión); luego post-auditoría y re-auditoría si hacen falta; parada antes de `/qa`.
Linaje: nace de `dev`.
- `flutter/MobileBaguer`: worktree `worktrees/MH-001/flutter/MobileBaguer`, `feature/MH-001`, HEAD `a9e22839`. **Sin push:** el remoto responde «Repository not found» desde el 2026-12-02. Los commits nuevos (`3d303ccb`, `7f873fc6`, `442e04b1`, `a9e22839`) solo están locales.
- `flutter/ConnectionAPI`: fuera de este REQ (D26).

Hecho:
- T1 `3d303ccb` · T4 `7f873fc6` · T2 `442e04b1` · T3 y T5 `a9e22839` (juntas porque comparten un renombre).
- Suite completa: 455 pasan y 1 falla, `estilos_test`, por archivos de cartera, pcc, pvp y activación de contratos; ningún archivo de malla. Fuera de malla la rama solo toca `test/architecture/linea_base.dart` (bajando).
- Spec: criterio 5 corregido (un tipo normal por encima de jornada + extras va a aprobación, como hoy en dev).

Pendiente:
- OPS-MH-001-2: back de temporada en `connectionapi-dev` para verificar criterios 2, 6, 7, 10 y 11 contra el API.
- OPS-MH-001-3: confirmar con back los nombres de los campos de `parametros` (la app lee `FechaDesdeTemporada`, `FechaHastaTemporada`, `HorasAdicionalesTemporada`), el formato de `validar-duplicado` (día 1 = domingo, `HH:mm`) y la forma del mensaje de rechazo.
- R6: pantallas en dispositivo contra el mockup (creación rediseñada, aprobación, malla del JI).
- Recuperar el acceso a los remotos para hacer push.

Avisos:
- En el worktree, `lib/data/auth/repositories/auth.dart` (`biometry: true`) y `.env` (`API_ENVIRONMENT="prod"`) tienen cambios locales que no son de MH-001: no se commitean.

No reabrir:
- D1–D33 y la partición T1–T5.
- «Asignar Malla» solo aprueba si el guardado de asignaciones se confirmó (decisión de T4).
- Un tipo de temporada existente sin parámetros de temporada no tiene tope superior.
- La tarjeta de temporada sigue visible al editar un tipo que ya es de temporada; `validar-duplicado` también se llama para tipos normales.
