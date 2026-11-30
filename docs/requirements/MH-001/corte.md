# Corte · MH-001 · 2026-11-30

Fase cerrada: iniciar
Siguiente: `/planear MH-001` en sesión nueva
Linaje: nace de `dev` en `flutter/ConnectionAPI` y `flutter/MobileBaguer` · Worktree: no creado · HEAD: —

Aprobado en esta sesión: spec con D1–D21 (D8 revisada por D16) y mockup `docs/mockups/MH-001-horario-diciembre.html`.
Hecho: brainstorming con terreno verificado por subagente (código de malla horaria solo en la célula flutter, `git fetch` de los dos repos, ninguna rama de malla pendiente en `origin/dev`); mockup en 4 pantallas, revisado por render en Node, no visto en navegador; spec aprobada; glosario del ecosistema con «Horario de diciembre» y «Pendiente por compensatorio».

Bloqueo: la definición real de las tablas y de los procedimientos `APP_MallaHoraria_*` no está en el repo; `/planear` necesita acceso de lectura a la base (`AGENTS.md` §Datos) para el DDL. Urgencia: la spec pide desplegar antes del 1 de diciembre de 2026.
Pendiente inmediato: `/planear MH-001`; primero leer la definición de la tabla de tipos, la de asignaciones y los procedimientos de creación, asignación y aprobación de malla.

No reabrir: D1–D21; la rama es `feature/MH-001` desde `origin/dev` (no `feature/malla-horaria`) y se crea en `/implementar`; el informe y el compensatorio de enero están fuera de alcance; el chip es cian `#00B7D4`, cerrado por defecto.
