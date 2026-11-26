# Corte · AQ-017 · 2026-11-26

Fase cerrada: implementar (T1–T3; T4 bloqueada)
Siguiente: `/implementar AQ-017` T4 cuando backend dé el dato de spec §8 punto 7; o `/auditoria AQ-017` sobre T1–T3 si el arquitecto decide auditar sin T4
Linaje: nace de `develop` (`be2e418`) · Worktree: `worktrees/AQ-017/quac/app-quac-v2` · Rama: `feature/AQ-017-certificados` pusheada · HEAD: `bee61af`

Aprobado en esta sesión: spec D1–D10, plan T1–T4, ficha; `AGENTS.md` del repo (`/doc-contexto`, commit `a834e3b`) y ficha `quac` en la raíz.
Hecho:
- T1 `e8aed8c`: opción del menú y lista de comercios, cliente HTTP propio con `TokenCrmBaguer` (sin Bearer).
- T2 `55740ed`: detalle con obligaciones tal como llegan y marca de cesión a TUAVAL.
- T3 `bee61af`: solicitud con envío único y frontera de sesión, confirmación con correo y 48 h, aviso del 400 con el texto del servicio, falla con línea de atención.
- Suite completa: 1688 tests en verde (línea base 1571); `analyze`, `custom_lint` y `format` limpios; `paz_y_salvo` y `core/auth` sin cambios.
- Toolchain instalado en esta máquina: fvm 4.3.2 (`dart pub global`) + Flutter 3.38.9. En PowerShell, anteponer `$env:LOCALAPPDATA\Pub\Cache\bin` al PATH.
- Mockup alineado: el aviso del 400 muestra solo el texto del servicio.

Bloqueo: T4 (aviso POR CUOTAS con cupo activo y sin saldo) espera de backend el dato que identifica ese caso (spec §8 punto 7). Sin código.
Verificaciones pendientes:
- R6: ver las pantallas en un dispositivo contra pruebas. Hace falta un `env.json` con `TOKEN_CRM_BAGUER` y el ítem `certificados_paz_y_salvo` publicado en get-web de pruebas.
- Los 8 puntos «Por confirmar con backend» de spec §8.
- OPS-AQ-017-1..3.
Pendiente inmediato: decidir si se audita T1–T3 ya o se espera T4.

No reabrir: D1–D10; partición T1–T4; cliente HTTP propio sin Bearer; la confirmación no muestra `documento`; la línea de atención solo aparece al fallar la solicitud y se asocia por `nombre`; el aviso del 400 lleva solo el texto del servicio; los montos se guardan como texto y los no numéricos se pintan tal cual.
