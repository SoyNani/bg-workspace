# Corte · AQ-017 · 2026-11-26

Fase cerrada: iniciar
Siguiente: `/planear AQ-017` (arrancó en la misma sesión a pedido del arquitecto)
Linaje: nace de `develop` (`be2e418`) · Rama: `feature/AQ-017-certificados` · Worktree: no creado · HEAD: —

Aprobado en esta sesión: spec con D1–D10; mockup `docs/mockups/AQ-017-certificados-paz-y-salvo.html`
Hecho: brainstorming con terreno verificado por subagentes (anexos de requisitos del PDF y de código); mockup de 16 estados ajustado (fila de comercio solo con ícono en círculo claro y nombre, sin valores inventados); spec aprobada.

Bloqueo: ninguno para planear. Para implementar el criterio 11 (aviso de POR CUOTAS con cupo activo) hace falta el dato de spec §8 punto 7.
Pendiente inmediato: partir la spec en tasks verticales con `to-tickets`.

No reabrir: flujo 1 (lista de comercios → detalle → solicitar); proxy de api-quac-v2 con `TokenCrmBaguer`; se lista `Empresas` y se llaman «comercios»; la cancelación de cupo va en un REQ aparte; AQ-007.6 no se toca; rama `feature/AQ-017-certificados` desde `develop`; la app no inventa valores ni supone reglas sin documentar.
