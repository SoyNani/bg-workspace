# Corte · SR-003 · 2026-11-10

Fase: implementar. T1–T6 tienen código y tests, pero no están marcadas `[x]` porque falta su verificación manual. T4 nació del pedido de la arquitecta del 2026-11-10 (D15 y D16).
Siguiente: el arquitecto verifica y luego corre `/implementar SR-003` (marca y audita), o pide marcar sin verificar y auditar.

Linaje: `feature/SR-003` nace de `origin/dev` (`f6cfa120`) en MobileBaguer. HEAD `8303b753`. **T5 y T6 no se pushearon:** el push falló con «Repository not found», que parece de credenciales; `origin/feature/SR-003` va en `6f1101d0`. Worktree: `worktrees/SR-003/flutter/MobileBaguer`, con `.env` en `API_ENVIRONMENT="local"` (el clon venía con `prod`).

Hecho:
- T1 `f9a11313`: prefactor en widgets y barril borrado. La página pasó de 1133 a 377 líneas.
- T2 `d91a2c65`: página nueva con «Todas» → `**TODAS**`, «Fecha final» hasta hoy + 1 año, icono de filtros en el AppBar, conteo y estados. La mutación del literal la detectan los tests.
- T3 `345186df`: tarjeta variante A, con los mismos datos y acciones.
- T4 `6f1101d0`: tarjeta con los campos de legacy (Muestras, Días atraso con negativos, todo siempre visible, Proyecto y #OP en letra pequeña, sin Cumplimiento ni Código) y la foto vertical 3:4 completa a la izquierda.
- T5 `e5ecbcff`: `COP1` y `COP2` desde la sesión, buscando `OP_CRR` en cualquier módulo (D17).
- T6 `8303b753`: Notitarea con `?nombreParametro=`, lectura de `valor` y respaldo `DIRPRODUC1` si viene vacío o el API responde 404 o 409 (D18).
- Suite 59/59. Analyze sin warnings: solo infos `withOpacity` preexistentes, en los diálogos y en la hoja.
- Revisores sin P0 en las tres tasks; los P2 están anotados en cada task.

Verificaciones pendientes (del arquitecto, con la app en local o dev, nunca PROD):
1. CA3: consultar con todo en «Todas». Debe responder 200 y el conteo debe coincidir con legacy. Eso confirma que `APP_SRCierresOP` acepta `**TODAS**` en marca, género y prenda.
2. A 390 px, comparar contra el mockup:
   - los filtros, el plegado con el icono y el conteo;
   - la ayuda inicial;
   - la carga, el vacío y el error con «Volver a intentar»;
   - la tarjeta.
3. Auditar con confirmación (queda «Auditado») y crear una Notitarea. La tarea debe quedar en Taskmania asignada al usuario del parámetro o a `DIRPRODUC1`, y debe verse el aviso de éxito.
5. OPS-SR-003-1: `COP1` y `COP2` existen bajo `OP_CRR` y están asignados. Probar con un usuario sin permisos: no ve el filtro Auditado ni los botones.
4. T1: que nada cambió visualmente antes del rediseño (queda cubierto con el punto 2).

Diferencias aceptadas contra el mockup:
- En el error no hay icono de filtros (D13).
- «Todas» se antepone en `CierreOpFiltros`.
- Cerradas y Programadas llevan separador de miles.
- La tarjeta sigue D15 y D16, no el mockup: la foto va al lado y los campos son los de legacy.

Riesgo: el conflicto con SR-002 en `cierre_op_page.dart`, que ahora es mayor porque la página se reescribió. El que se integre segundo lo resuelve. SR-002 solo cambiaba el selector por el compartido.

No reabrir:
- La spec D1–D14 y el plan T1–T3.
- Sin ConnectionAPI.
- Las acciones con su lógica actual.
