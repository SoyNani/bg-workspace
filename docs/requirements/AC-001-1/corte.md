# Corte · AC-001-1 · 2026-11-18

Fase cerrada: implementar + auditoria (APPROVED, sin P0/P1)
Siguiente: `/qa AC-001-1` en sesión nueva
Linaje: nace de `feature/AC-001` (@ `47240103`, que no se movió durante la sesión) · Worktree: `worktrees/AC-001-1/flutter/MobileBaguer` · HEAD: `bbf83e7e` (pusheado a `origin/feature/AC-001-1`)

Aprobado en esta sesión: plan T1 (al invocar `/implementar`).
Hecho:
- T1, filtro por estado de gestión (`bbf83e7e`): 14 tests nuevos; la carpeta da 40/40 y la suite completa 276/276. `flutter analyze` sin errores ni warnings. Revisión en dos ejes sin P0 ni P1.

Bloqueo: Ninguno.
Verificaciones pendientes:
- R6: captura a 390 px de la hoja abierta y del ícono activo frente a la variante A del mockup. No hubo sesión para levantar la app.
- Literales de `estadoGestion` en el SP `APP_GetLogInactivacionesByFecha`.
Notas del worktree: el `.env` del worktree apunta a `API_ENVIRONMENT="dev"`, copiado del de AC-001, que ahora está en prod. `pubspec.lock` quedó modificado por `pub get` y no se commiteó.
Pendiente inmediato: decidir los 2 P2 de `auditoria.md` (el ícono de filtro no se anuncia como botón ni como deshabilitado; el criterio 8 se prueba con la misma lista y sin Hasta). Si se corrigen, `/fix AC-001-1`; si no, `/qa AC-001-1` con R6 (6 casos a 390 px, revisando el glifo de `filter_list`).

No reabrir: D1–D8, la variante A del mockup y la partición en una task.
