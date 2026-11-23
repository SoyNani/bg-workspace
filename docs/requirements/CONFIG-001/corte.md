# Corte · CONFIG-001 · 2026-11-19

Fase cerrada: implementar (código completo; falta verificación en dispositivo)
Siguiente: verificación manual de la arquitecta (abajo); con ella, `/implementar CONFIG-001` marca T1 y T2 `[x]` y encadena `/auditoria`
Linaje: nace de `dev`
- `flutter/MobileBaguer`: `feature/CONFIG-001` desde `origin/dev` (8bb26938) · Worktree: `worktrees/CONFIG-001/flutter/MobileBaguer` · HEAD: `0ad85a65` (incluye la corrección D14) · **sin push** (D3), sin upstream.
- `flutter/ConnectionAPI`: rama local `feature/CONFIG-001` desde `origin/dev` (695264e), vacía, sin push (D3, D7).

Aprobado en esta sesión: spec D1–D13 y mockup (iniciar); plan T1–T2 (planear); implementación de T1 y T2 (en la misma sesión a pedido de la arquitecta).
Hecho:
- T1 `6f156842`: permiso de ubicación al arrancar (solo empresa) y texto de iOS. `flutter test` del servicio 7/7, `flutter analyze` sin hallazgos.
- T2 `83ed2d6e`: filas «Latitud» y «Longitud» en Perfil > Configuración. Tests del perfil 14/14, `flutter analyze` sin hallazgos.
- Suite completa del repo: 331/331 en verde. Diff contra `origin/dev`: los 10 archivos del plan, sin scope creep.
- Revisión de dos ejes por task: sin P0/P1; P2 anotados en `plan.md`.
- `repos/flutter/MobileBaguer/AGENTS.md` (local, no versionado): corregida la nota de pruebas (`test/` ignorado, `git add -f`).

Bloqueo: sin dispositivo ni navegador en la sesión; las verificaciones manuales del plan no se pudieron correr.
Verificaciones pendientes (de la arquitecta, en un Android con `flutter run`):
1. `--flavor empresa -t lib/main.dart`, permiso revocado: diálogo de ubicación después del de notificaciones; negar y reabrir → aparece otra vez.
2. Perfil empresa: con permiso → coordenadas con 6 decimales; GPS apagado → filas vacías sin mensaje; permiso revocado → abrir el perfil no muestra diálogo.
3. `--flavor vendedor -t lib/main_vendedor.dart`: sin diálogo de ubicación y sin filas en el perfil.
4. Captura del perfil a 390 px frente a `docs/mockups/CONFIG-001-ubicacion-perfil.html` (R6). iPhone si hay equipo (texto de D10).
Pendiente inmediato: con las verificaciones hechas, `/implementar CONFIG-001` (marca `[x]` con la evidencia y lanza la auditoría). `pubspec.lock` del worktree quedó modificado por `pub get`; no se commitea.

No reabrir: D1–D13; T1/T2 y su código; sin back; **sin push** de ramas ni de `docs/` hasta que la arquitecta lo pida.
