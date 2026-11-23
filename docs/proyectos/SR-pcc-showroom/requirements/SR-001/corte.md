# Corte · SR-001 · 2026-11-09

Fase cerrada: implementar (código completo; faltan verificaciones externas)
Siguiente: `/implementar SR-001` en sesión nueva, para cerrar las verificaciones y marcar `[x]`; después sigue la auditoría
Linaje: nace de `origin/dev` en los dos repos · Worktrees: `worktrees/SR-001/flutter/ConnectionAPI` y `worktrees/SR-001/flutter/MobileBaguer` · HEAD: ConnectionAPI `bf5c25c`, MobileBaguer `4c5a7d87`

Aprobado en esta sesión: plan T1 y T2 (por la invocación de `/implementar`).

Hecho:
- **T1**, Abiertos de punta a punta (`715ad78` / `97ae5ea2`).
- **T2**, Cerrados de punta a punta (`bf5c25c` / `4c5a7d87`).
- `dotnet build` dio 0 errores y `flutter test` 10/10 en verde.
- Revisión en dos ejes por task: T1 sin P1 aceptados; T2 con 2 P1 corregidos.

Bloqueo:
- **Push fallido** en los dos repos: «Repository not found» con la credencial de esta máquina (el fetch sí funciona, así que es falta de permiso de escritura). La persona corre `! git -C worktrees/SR-001/flutter/ConnectionAPI push -u origin feature/SR-001`, y lo mismo para `worktrees/SR-001/flutter/MobileBaguer`.
- **Acceso a datos no disponible** para el agente.

Verificaciones pendientes (acumuladas; ninguna task tiene `[x]` hasta cerrarlas):
1. OPS-SR-001-2, con `sp_helptext`:
   - Que existen `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado`.
   - Que sus columnas coinciden con NumeroProyecto, Referencia, Descripcion, UnidadesCortar, DiasEncorte, Marca, Genero, TipoPrenda y Cantidad.
   - Que los parámetros del de cerrados se llaman exactamente `@fechaInicio` y `@fechaFin`, porque Dapper enlaza por nombre. Si se llaman distinto, hay que ajustar `ProductoRepository`.
2. Probar los GET contra ConnectionAPI dev:
   - `GET api/producto/pcc-corte/abiertos`.
   - `GET api/producto/pcc-corte/cerrados?desde=2026-10-01&hasta=2026-10-31`.
   - El mismo endpoint con `desde=2026-11-15&hasta=2026-11-10`, que debe dar 400.
   - Comparar con `POST ShowRoom/PCCCorte` y `ShowRoom/PCCCorteCerrados` de legacy.
3. OPS-SR-001-1: dar de alta `PCC_COR` bajo Producto, asignarlo a un usuario y ver la pantalla en la app a 390 px junto al mockup.

Pendiente inmediato: cerrar las verificaciones 1 a 3 y marcar T1 y T2 `[x]`. Con todo `[x]`, `/auditoria SR-001`.

Notas para el arquitecto:
- `test/` está en el `.gitignore` de MobileBaguer; el test de PCC Corte se agregó con `-f`.
- El `.env` del worktree front apunta a `prod` (`API_ENVIRONMENT`): antes de levantar la app, cámbialo a dev.
- ADR-001 dice que los números que llegan como texto se convierten en ConnectionAPI, pero la D10 de la spec los deja como texto. Se implementó D10; si el ADR debe mandar, va como REQ hijo.
- La imagen de `PCC_COR` en `module_images.dart` es una URL externa provisional.

No reabrir:
- La spec D1 a D14 y el plan T1 y T2.
- Reintentar repite el rango de la consulta que falló.
- Cada pestaña conserva su resultado.
- Fecha máxima del selector en hoy + 365.
