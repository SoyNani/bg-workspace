# Corte · AQ-017 · 2026-11-27

Fase cerrada: implementar (T1–T3 y T5; T4 bloqueada)
Siguiente: pushear `feature/AQ-017-certificados` cuando se renueven las credenciales de GitHub; probar en dispositivo contra pruebas (R6). Después, `/implementar AQ-017` T4 cuando backend dé el dato de spec §8 punto 7, o `/auditoria AQ-017` sobre T1–T3 y T5 si el arquitecto decide auditar sin T4.
Linaje: nace de `develop` (`be2e418`) · Worktree: `worktrees/AQ-017/quac/app-quac-v2` · Rama: `feature/AQ-017-certificados` · HEAD local: `d2328e7` · origin en `bee61af` (falta pushear T5)

Aprobado: spec D1–D11, plan T1–T5, ficha; `AGENTS.md` del repo (`a834e3b`) y ficha `quac` en la raíz.
Hecho:
- T1 `e8aed8c`: opción del menú y lista de comercios, cliente HTTP propio con `TokenCrmBaguer`.
- T2 `55740ed`: detalle con obligaciones tal como llegan y marca de cesión a TUAVAL.
- T3 `bee61af`: solicitud con envío único y frontera de sesión, confirmación con correo y 48 h, aviso del 400 con el texto del servicio, falla con línea de atención.
- T5 `d2328e7` (2026-11-27, D11): backend cambió el contrato. Las rutas van sin `{nit}` (`GET /Empresas`, `GET /{empresa}`, `POST /{empresa}/Solicitar`), el NIT sale del Bearer y el cliente propio adjunta `Authorization: Bearer` + `TokenCrmBaguer`. Un 401 sigue sin cerrar la sesión. 464 tests de la verificación en verde.
- get-web de pruebas ya publica el ítem `certificados_paz_y_salvo` («Certificados, Paz y Salvo»).
- Toolchain en esta máquina: fvm 4.3.2 + Flutter 3.38.9. En PowerShell, anteponer `$env:LOCALAPPDATA\Pub\Cache\bin` al PATH. fvm imprime «Can't load Kernel binary: Invalid SDK hash», que es inofensivo.

Bloqueos:
- Push: `git push` y `git ls-remote` responden «Repository not found». La credencial de GitHub guardada (Git Credential Manager) ya no tiene acceso a `Digital-Baguer/app-quac-v2`.
- T4 (aviso POR CUOTAS con cupo activo y sin saldo) espera el dato de spec §8 punto 7. Sin código.
Verificaciones pendientes:
- R6: ver la lista, el detalle y la solicitud en dispositivo contra pruebas (`env.json` con `TOKEN_CRM_BAGUER`; correr con `--dart-define-from-file=env.json`).
- Puntos «Por confirmar con backend» de spec §8. OPS-AQ-017-1..3.
- Suite completa del repo (la última corrida completa fue en T3: 1688).

No reabrir: D1–D11; partición T1–T5; cliente HTTP propio con Bearer que solo se adjunta, sin cerrar sesión ante 401; la confirmación no muestra `documento`; la línea de atención solo aparece al fallar la solicitud y se asocia por `nombre`; el aviso del 400 lleva solo el texto del servicio; los montos se guardan como texto y los no numéricos se pintan tal cual.
