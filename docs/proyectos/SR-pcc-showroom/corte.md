# Corte · SR-004 · 2026-11-11

Fase: implementar. T1–T4 tienen código y tests en verde, pero ninguna está `[x]` porque faltan verificaciones contra local o dev.
Siguiente: hacer las verificaciones de abajo y luego `/implementar SR-004`, que marca `[x]` y lanza la auditoría.

HEAD por repo, ninguno pusheado:
- ConnectionAPI `feature/SR-004` = `39028c7` (D14, genero opcional), sobre `14e406b` (T2) y `9a83a3c` (T1), base `dev` `d677c2c`.
- MobileBaguer `feature/SR-004` = `69632b8f` (D14, «Todas» en Género), sobre `2430bb54` (T4), con `5815fc65` (T3) y `b89bae3d` (T1), base `feature/SR-002` `c8b8d64d`.

**Push bloqueado.** GitHub responde «Repository not found» en los dos repos, y también en SR-003. Parece un problema de credenciales. Lo corre la arquitecta:
- `! git -C worktrees/SR-004/flutter/ConnectionAPI push -u origin feature/SR-004`
- `! git -C worktrees/SR-004/flutter/MobileBaguer push -u origin feature/SR-004`
- `! git -C worktrees/SR-003/flutter/MobileBaguer push origin feature/SR-003`

Suite de MobileBaguer: 94/94. En el worktree de MobileBaguer quedan sin commitear dos cambios de la arquitecta (`module_images.dart` y `en_espera_card.dart`); no se tocaron. ConnectionAPI: `dotnet build` sin errores; no tiene proyecto de pruebas. El `.env` del worktree de MobileBaguer apunta a `local`.

Verificaciones pendientes, todas contra local o dev, nunca PROD:
1. T1:
   - `GET api/producto/en-espera?genero=Mujer&tipoEspera=Zona Franca` responde 200, y el conteo coincide con legacy.
   - `?genero=Mujer` sin tipo y `?tipoEspera=Otro` responden 400.
   - D14: `?tipoEspera=Zona Franca` sin género responde 200; `sp_helptext APP_SREnEspera` confirma que acepta `**TODAS**` en género, y el conteo coincide con legacy.
2. T2:
   - El conteo y las referencias con Congelado coinciden con legacy.
   - Con Zona Franca, el resultado no cambia frente a T1.
   - `sp_helptext APP_SREnEspera`, para saber si ya filtra los congelados.
   - Si los nombres de columna no coinciden con la entidad, la tarjeta se ve vacía.
3. T3 y T4: la pantalla a 390 px contra `docs/mockups/SR-004-en-espera.html`, con fotos verticales reales y referencias con y sin «Stock tienda».
4. Cambiar la imagen provisional de `PCC_ESP` en `module_images.dart`, que hoy es la misma de `PCC_OPC`.

OPS: OPS-SR-004-1, alta y asignación de `PCC_ESP`, antes de probar con usuarios y antes del deploy.

P2 anotados en cada task del plan. No reabrir: la partición, D1–D14 y el movimiento de `opcionesSinTodas` a shared.
