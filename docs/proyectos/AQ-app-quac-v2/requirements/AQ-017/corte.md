# Corte · AQ-017 · 2026-12-01

Fase cerrada: auditoria (`auditoria.md`, veredicto **APPROVED**, sin P0/P1)
Siguiente: `/qa AQ-017` en sesión nueva. Si la arquitecta marca los P2 recomendados, antes va `/post-auditoria AQ-017`.
Linaje: nace de `develop` (`be2e418`) · Worktree: `worktrees/AQ-017/quac/app-quac-v2` · Rama: `feature/AQ-017-certificados` · HEAD local: `0c23a6e` (17 commits sin push)

Aprobado en esta sesión: veredicto APPROVED. Panel R1, R2, R3, R4, R6 y R7. La auditoría la hizo la misma sesión que implementó los ajustes (sesgo declarado), así que se recomienda otra en sesión nueva.
Hecho:
- Ajustes 2026-11-30/12-01: confirmación a pantalla completa, bloque del paz y salvo, comercios en tarjetas, «Antes de cancelar tu cupo», preguntas, «Conservar mi cupo», PQR por `POST /v2/pqr` con `nitEmpresa`, el 409 del CRM tratado como el 400.
- La arquitecta confirma que `/v2/pqr` ya registra en pruebas.
- Suite completa en verde con el código comprometido (1.737). Las 5 rojas de `icono_app_service_test` son del cambio local `kDebugMode`, que no se sube.

P2 recomendados para `/post-auditoria`, si la arquitecta los marca:
1. El back tras «Recibimos tu solicitud» permite una segunda PQR.
2. Un 2xx mal formado se muestra como «no pudimos registrar».
3. Documentación desactualizada: README del feature, iteración, `AGENTS.md` y spec §4/D7.

Bloqueo:
- Push: GitHub responde «Repository not found» para `Digital-Baguer/app-quac-v2` y para el workspace. Hay que renovar la credencial en Git Credential Manager.
- T4 espera el dato de backend (spec §8 punto 7).

Pendiente inmediato: renovar la credencial y hacer push de la rama, sin `lib/core/icono_app/icono_app_service.dart`, que es solo local. Luego `/qa AQ-017` con la lista de pantallas de R6 que está en `auditoria.md` §Limitaciones.

No reabrir:
- D1–D11 y la partición T1–T5.
- La PQR va por `/v2/pqr` y no por `CancelacionCupo` (arquitecta, 2026-12-01).
- `nit_comercio` sale de `nitEmpresa`.
- El 409 del CRM se muestra como el 400.
- «Conservar mi cupo» con el tono `neutro`.
- El cambio local del ícono no se commitea.
