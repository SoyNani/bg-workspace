# Corte · MH-001 · 2026-12-03

Fase cerrada: replanear (spec revisada D26–D33 y plan T1–T5, solo app)
Siguiente: `/implementar MH-001` (en esta sesión, porque la arquitecta pidió continuar)
Linaje: nace de `dev`.
- `flutter/MobileBaguer`: worktree `worktrees/MH-001/flutter/MobileBaguer`, `feature/MH-001`, HEAD `d5437562` (front de la versión «diciembre», base del plan nuevo).
- `flutter/ConnectionAPI`: fuera de este REQ (D26). No había nada escrito: ni worktree ni rama.

Aprobado: spec D1–D33 (D26–D33 del 2026-12-03: el back lo hace otro equipo, nombre «Horario de temporada», parámetros de temporada, ventana desde el domingo de la semana de «desde» hasta «hasta», reglas solo en la app, motivo del rechazo de asignación, aviso sin marca, `validar-duplicado`), plan T1–T5, diseño del modal (D25).

Pendiente inmediato:
- T1 ∥ T4, luego T2, T3 y T5.
- OPS-MH-001-3: confirmar con back los nombres de campos de `parametros`, el mensaje de rechazo y si ya hay una rama de la app con `validar-duplicado`.
- Verificaciones contra `connectionapi-dev` cuando el back esté publicado (OPS-MH-001-2), y pantallas en dispositivo (R6).

Avisos:
- Los remotos de `MobileBaguer`, `ConnectionAPI` y del workspace responden «Repository not found» desde el 2026-12-02: no hay push hasta recuperar el acceso.
- `lib/data/auth/repositories/auth.dart` tiene un cambio local en el worktree (`biometry: true`) que no es de MH-001: no se commitea.

No reabrir:
- D1–D33 y la partición T1–T5.
- En `dev`, «Asignar Malla» aprueba directo: el aviso de temporada solo aparece si el JI tiene empleados de temporada.
- El `horasExtra` que se envía al aprobar un tipo de temporada son las extras sin las horas por compensar.
