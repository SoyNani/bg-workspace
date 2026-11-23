# Corte · PBX-001 · 2026-11-17

Fase cerrada: fix (diseño de la vista PBX y filtro arriba); sigue abierta la verificación en dispositivo de T2 y T3
Siguiente: el arquitecto valida el ajuste y verifica T2 y T3 en dispositivo; luego `/auditoria PBX-001` en sesión nueva
Linaje: `flutter/ConnectionAPI` `feature/PBX-001` desde `dev` (`b8e1a00`), HEAD `89210be`, pusheada · `flutter/MobileBaguer` `feature/PBX-001` desde `dev` (`29072fdc`), HEAD `7919efb9`, pusheada
Worktrees: `worktrees/PBX-001/flutter/ConnectionAPI`, `worktrees/PBX-001/flutter/MobileBaguer` (su `.env` local apunta a `dev`)

Hecho en esta sesión:
- Fix de diseño (`041c428e`): filtro de fechas propio de PBX en una fila neutra que consulta al confirmar el calendario; tarjetas compactas solo en PBX con `StatCardCompacto`; Recaudo y Externos sin cambios. 4 tests nuevos, suite 266/266. Detalle en «Ajustes post-entrega» de `plan.md`.
- Fix de orden (`7919efb9`): el filtro de fechas va arriba de la vista también con datos; se aparta del orden de spec §2/D16 por decisión del arquitecto. El test toma el texto de carga acortado por el arquitecto en `f7b510a4` («Consultando el servidor de llamadas.», también distinto de spec §2). Suite 266/266.
- Diagnóstico del timeout de Recaudo (2026-11-13): no viene de PBX-001. DEV tardó 30 s en `/recaudo` y la app corta a 15 s (límite general de `DioClient`, igual en `dev`); minutos después respondió en 2,3 s. Fix posible fuera de este REQ: `kTimeoutConsultaPesada` en `estadistica_recaudo_api_service.dart`.

Estado de tasks: T1 `[x]`; T2 y T3 `[ ]` hasta verificarlas en dispositivo.
Pendiente inmediato:
1. Recorrer en un teléfono la verificación de T2 y T3 y el fix de diseño; marcar `[x]`.
2. OPS-PBX-001-1: confirmar que el servidor DEV/PROD de `ConnectionAPI` alcanza `IPSERVIDORIVR` e `IPSERVIDORIVR_ANTERIOR`.
3. `/auditoria PBX-001`.

Worktree de MobileBaguer limpio.

No reabrir: D1–D16; mockup; partición T1–T3; base `dev`; contrato de T1; filtro propio de PBX, compacto solo en PBX y filtro arriba (decididos 2026-11-17)
