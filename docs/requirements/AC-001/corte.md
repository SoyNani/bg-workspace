# Corte · AC-001 · 2026-11-18

Fase cerrada: fix (fechas aaaa-mm-dd en tarjetas; estado de gestión tal como llega de la API, vacío o nulo «Sin gestión»)
Siguiente: el arquitecto autoriza el push de `47240103`, valida en el dispositivo y luego `/qa AC-001` en sesión nueva
Linaje: nace de `dev` (`flutter/MobileBaguer`) · Worktree: `worktrees/AC-001/flutter/MobileBaguer` · HEAD: `47240103` (local, 1 adelante de `origin/feature/AC-001`)

Aprobado en esta sesión: `estadoGestion` se muestra tal como lo envía la API (ERP, APP…) en `brand400`; nulo o `""` → «Sin gestión» en azul; fechas de tarjeta `aaaa-mm-dd`.
Hecho:
- Fix (`47240103`): fechas de las tarjetas en aaaa-mm-dd; `estadoGestion` tal cual llega (la API manda `""`, no `null`, por eso no se veía «Sin gestión»); con texto → `brand400`; vacío o nulo → «Sin gestión» en azul. Reemplaza `7a0cae47` (lista fija ERP/APP, vacío oculto). Se aparta de spec §3.9 por decisión del arquitecto.
- Tests: `activacion_contratos` en verde; suite completa 262/262; `flutter analyze` sin errores ni warnings.

Bloqueo: Ninguno (el acceso a GitHub volvió).
Verificaciones pendientes:
- Ver en el dispositivo tarjetas con ERP, APP (brand400), estado vacío («Sin gestión», azul) y fechas aaaa-mm-dd.
- Que el arquitecto vea «Logs» en el menú con su usuario y que un usuario sin `ACT_LOG` no la vea (del fix anterior).
- R6: captura real de las dos pantallas frente al mockup a 390 px.
- Formato de las fechas que devuelve el backend (si llegan con `Z`, se muestran sin pasar a hora local).
Notas del worktree: `.env` apunta a `API_ENVIRONMENT="dev"`. `pubspec.lock` modificado por `pub get`, sin commitear. `/test/` está en `.gitignore`: los tests se agregan con `git add -f`.
Siguen abiertos los 3 P2 de `auditoria.md` (mensaje en inglés ante un 429, ✕ girada 45°, opciones a 70 px de la barra).

No reabrir: D1–D13 (D4 ya corregida a permiso), la partición T1–T2, la copia del patrón de Historial y Gastos sin refactor, estado tal como llega de la API, «Sin gestión» para vacío o nulo, fechas aaaa-mm-dd en tarjetas.
