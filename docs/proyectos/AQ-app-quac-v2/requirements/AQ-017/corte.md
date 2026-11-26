# Corte · AQ-017 · 2026-11-26

Fase cerrada: planear
Siguiente: `/doc-contexto quac/app-quac-v2` (el repo no tiene `AGENTS.md`) y luego `/implementar AQ-017` en sesión nueva
Linaje: nace de `develop` (`be2e418`) en `quac/app-quac-v2` · Rama: `feature/AQ-017-certificados` · Worktree: no creado · HEAD: —

Aprobado en esta sesión: spec con D1–D10 (fase iniciar); plan T1–T4 y ficha (fase planear); mockup alineado con la spec.
Hecho: plan con trazabilidad completa (8/8 bullets de spec §2); ficha con 4 subtareas [F] + QA; mockup sin `documento` en la confirmación y sin línea de atención en el error del detalle.

Bloqueo: T4 espera de backend el dato que identifica a POR CUOTAS con cupo activo y sin saldo (spec §8 punto 7). T1–T3 no tienen bloqueo.
Pendiente inmediato: crear la rama `feature/AQ-017-certificados` desde `origin/develop` y arrancar T1.

No reabrir: partición T1–T4; cliente HTTP propio del feature, sin Bearer, para que un 401 no cierre la sesión; la confirmación no muestra `documento`; la línea de atención solo aparece al fallar la solicitud y se asocia por `nombre`; todo lo que está en «No reabrir» del corte de iniciar (D1–D10).
