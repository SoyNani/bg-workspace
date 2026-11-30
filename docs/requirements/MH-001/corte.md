# Corte · MH-001 · 2026-11-30

Fase cerrada: planear (en la misma sesión de iniciar, porque la arquitecta lo pidió)
Siguiente: `/implementar MH-001` en sesión nueva
Linaje: nace de `dev` en `flutter/ConnectionAPI` y `flutter/MobileBaguer` · Worktree: no creado · HEAD: —

Aprobado en esta sesión: spec con D1–D21 (D8 revisada por D16), mockup `docs/mockups/MH-001-horario-diciembre.html`, plan T1–T4 con reparto «una persona».
Hecho: spec, mockup, plan y ficha escritos. El terreno del código lo leyó un subagente: no hay tests de malla en ningún repo, `ConnectionAPI` no tiene `AGENTS.md` ni proyecto de tests, y las reglas y el cálculo de horas extras viven en los procedimientos SQL.

Bloqueo: acceso a datos caído. `AGENTS.md` §Datos no dice cómo consultar `pruebasbd`. Para T1 y T4 hay que leer la definición real de la tabla de tipos, la de asignaciones y los procedimientos `APP_MallaHoraria_*` (OPS-MH-001-0). Plazo de la spec: en producción antes del 1 de diciembre de 2026.
Pendiente inmediato: `/implementar MH-001` en sesión nueva. Decisión de la arquitecta (2026-11-30): sin acceso a la base, avanzar **solo la parte de `flutter/MobileBaguer`** de T1 a T4 (reglas, chip, selector, confirmación y tests) sobre el contrato del plan, en `worktrees/MH-001/flutter/MobileBaguer` desde `origin/dev`. El back y el SQL de `ConnectionAPI` esperan el acceso de lectura (OPS-MH-001-0). Ninguna task se marca `[x]` hasta que esté su parte de back.

No reabrir: D1–D21; partición T1–T4 (T1 primero y T2 ∥ T3 ∥ T4); reparto una persona; rama `feature/MH-001` (no `feature/malla-horaria`); informe y compensatorio de enero fuera de alcance; chip cian `#00B7D4` cerrado por defecto.
