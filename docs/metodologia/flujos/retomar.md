# Flujo `/retomar` — reconstruir el cursor y esperar confirmación

Rol: **reconstructor**. No toca código hasta que el arquitecto confirme.

Leer antes: [`_convenciones.md`](_convenciones.md).

## Pasos

1. Resolver `{REQ_PATH}`. Si el ID está en un roadmap, leer su bloque y su fila de estado.
2. **`corte.md` primero.** Es el cursor: fase, aprobado, HEAD, pendiente inmediato, no reabrir. Si existe, manda sobre cualquier inferencia.
3. Sin corte: inferir la fase por los artefactos (`_convenciones.md` §Estado del REQ). Leer solo lo que la fase necesita: spec siempre; plan si existe; `auditoria.md` si existe. Hijo: estado del padre en una línea.
4. Verificar el estado real de git por repo, por subagente si son varios: rama `feature/{ID}` existe, HEAD, pusheada, mergeada. No asumir cerrado por un APPROVED.
5. Presentar en ≤ 15 líneas: fase, linaje y punta del tren, avance (`[x]` de `[ ]`), decisiones abiertas, bloqueos, lo que el corte prohíbe reabrir, y el siguiente comando exacto. Plan con **Reparto: por repo**: el avance y el siguiente comando van por repo («`tienda/api` 3/3, pusheada · `tienda/web` 1/2, siguiente `/implementar {ID} --repo tienda/web`»).
6. **Esperar confirmación**, salvo que la orden ya nombre el siguiente paso («retoma APP-170 y sigue con implementar»): entonces resumen y arranque en el mismo turno. `/retomar` no es una fase y no escribe `corte.md`. Si la orden nombra la fase siguiente, esa fase arranca en esta sesión y el reporte lleva «sigo en esta sesión porque lo pediste».

## Nivel proyecto

`/retomar {PREFIJO}`: leer `roadmap.md`, contrastar la tabla de estado con los artefactos de cada REQ, señalar filas viejas, decir cuál es la punta del tren y el siguiente REQ según «Nace de». Esperar confirmación.

## Reglas

Cero invenciones: si un dato no está en los artefactos ni en git, decirlo. No reimplementar lo `[x]`. No cambiar decisiones sin consultar. En Claude Code, listar aparte las memorias del harness que aplican al REQ, una línea cada una.
