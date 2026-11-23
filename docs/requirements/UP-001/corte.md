# Corte · UP-001 · 2026-11-12

Fase cerrada: implementar (código completo; ninguna task en `[x]` porque falta la verificación del arquitecto)
Siguiente: el arquitecto hace las verificaciones de abajo; luego `/implementar UP-001` en sesión nueva para marcar `[x]` con su evidencia, y con todo `[x]`, `/auditoria UP-001`
Linaje: nace de `feature/unificar-permisos` (9990519a, sin cambios al cerrar) · Worktree: `worktrees/UP-001/flutter/MobileBaguer` · HEAD: `b08a9fbf` (pusheado a `origin/feature/UP-001`)

Aprobado en esta sesión: spec D1–D11, plan T1–T4 (fases anteriores, misma sesión a pedido del arquitecto)
Hecho:
- T1 `aefc953c` pestaña Soportes con búsqueda e historial
- T2 `c94df0cc` adjuntar soporte posterior desde el historial
- T3 `1e60ebab` adjuntar desde la tarjeta pendiente
- T4 `1dac6a7f` eliminar el soporte posterior propio
- Ajuste `8eab786f` (2026-11-12): el historial consulta `PermisosNomina/Soportes` y muestra «Soporte cargado» y «Ver soporte» si el permiso ya tiene soporte posterior; antes seguía en «Falta soporte»
- Ajuste `f6ff9541` (2026-11-12): la tarjeta de pendientes tampoco ofrece «Adjuntar soporte» si el permiso ya tiene soporte posterior cargado (consulta `PermisosNomina/Soportes` solo para el jefe)
- Ajuste `c0b0f7be` (2026-11-12): «Ver soportes» envía `usuario` y lee los soportes con tipos tolerantes; antes mostraba «Error al cargar soportes»
- Ajuste `24464b02` (2026-11-12): `PermisosNomina/Soportes` responde envuelto (`result.soportes`); la app ahora lo lee. Era la causa de «Falta soporte» y de «Error al cargar soportes»
- Merge de `dev` (`3c8b917d`) en `feature/UP-001`, `048e7cdb` (2026-11-12): 3 conflictos resueltos conservando los dos lados. Historial: versión de UP-001 con el `_readId` de dev. Tarjeta: chat y «Mensajes» de dev junto a «Ver soportes» y «Adjuntar soporte». Suite 224/224, 0 errores de análisis
- Merge de `laura-dev` (`902a6c60`, módulo SYNC de sincronización en tiendas) en `feature/UP-001`, `b08a9fbf` (2026-11-12): un conflicto en `module_images.dart` (`CXP_PROV` de dev y `SYNC`), se dejaron las dos. Suite 225/225, 0 errores de análisis
- Cada task: ejecutor con TDD, revisión en dos ejes y P1 aceptados corregidos
- Suite completa del repo 74/74; analyze sin nuevos; LF; tests agregados con `git add -f` (precedente en `dev`)

Bloqueo: la sesión no tiene permiso para autenticarse contra la API externa (`apibaguer.azurewebsites.net`, es PROD), y adjuntar o eliminar escribe en PROD. Toda la verificación real queda del arquitecto.

Verificaciones pendientes (arquitecto):
1. D8: respuesta real de `GET PermisosNomina/estadisticas/{nit}/H` con `idPermiso` y `tareaSoporte`, y qué campo indica «tiene soporte» (hoy `conSoporte = requiereSoporte && !tareaSoporte`). Si no vienen, T1 debe ajustarse y se le piden a quien mantiene la API.
2. Pantalla con usuario `PERMISO` (pestañas, búsqueda, historial) y con usuario solo `PERM_NOM` (como antes, sin pestañas ni «Adjuntar soporte»).
3. Adjuntar un PDF en un permiso de prueba desde el historial y desde la tarjeta; verlo en «Ver soportes» con fecha y usuario; confirmar que la API devuelve `soporte = "Si"` después. Al buscar de nuevo al empleado, el permiso debe seguir en «Soporte cargado» con «Ver soporte».
4. Eliminar ese soporte; ver que el permiso vuelve a «Falta soporte»; abrir «Ver soportes» desde CEO y ver que no hay «Eliminar».

Pendiente inmediato: las verificaciones 1–4 con la app compilada desde `feature/UP-001`.

No reabrir: D1–D11, partición T1–T4, base `feature/unificar-permisos`, «Eliminar» apagado por defecto en la hoja compartida, sin usuario de sesión no se envía, P2 anotados en cada task del plan.
