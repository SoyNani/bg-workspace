# PVP-001 · Brainstorming — PVP: filtrar por estado y buscar en el listado de recepciones

> **Fecha:** 2026-12-01 · **Tamaño:** acotado · **Nace de:** `dev`
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> necesito hacer un ajsute en el modulo de Proceso de Recepción, Aprobación de PVP y Consolidación de Mercancía mejor conocido como PVP en la pagina principal donde se listan las recepciones, quieor un filtro para lsitar por estado, quieor un icono que al abririlo muestre un sheet con los estados y me liste las recepciones segun ese estado, adicional quiero un campo de bsuqueda donde pueda ingresar el nombre o descipcion y que me traiga las coincidencias con base en el listado que tenga ese empleado, quiero que hagas una rama con origen dev, y mergea en esa rama lo que haya de feature/rutero-produccion-ajustes

Fuente: arquitecto (Laura L), `/iniciar`, 2026-12-01.

## 2. Terreno verificado

Subagente sobre `origin/dev` de `flutter/MobileBaguer` tras `git fetch`, 2026-12-01:

- `feature/rutero-produccion-ajustes` ya está contenida en `origin/dev` en `MobileBaguer` y en `ConnectionAPI` (`merge-base --is-ancestor`, 0 commits por fuera, no toca PVP). `feat/pvp` también está en `dev`: el módulo PVP completo vive en `origin/dev`.
- Pantalla: `lib/presentation/modules/producto/pvp/pages/pvp_page.dart` («Aprobación de PVP»), `ListView` de `PvpFacturaCard`. Hoy solo tiene `PvpRolSelector`; no hay filtro ni búsqueda.
- Datos: GET `ComprasRecepcionApp/bandeja` del ERP (`ApiType.erpBaguer`, no `ConnectionAPI`), con `usuario`, `rol` e `idCompra`. No acepta estado ni texto. Trae toda la bandeja del usuario y rol, sin paginación. El código del ERP no está en el workspace.
- Cada recepción trae `factura`, `nombreProveedor`, `descripcion`, `marca`, `categoria`, `nombreCoordinador`, `estado` y `estadoNombre` (texto libre, sin enum). No hay un campo «nombre» de la recepción. `pvp_ui.dart:77-95` agrupa `estadoNombre` por subcadena para el color.
- Para reutilizar: `SearchAndFilterRow` y su bottom sheet en `cedi/traslados_sin_consolidar/widgets/traslado_atrasado_card.dart`; `PvpEstadoFiltros` (chips con conteo, hoy sobre referencias).
- `legacy/App` no tiene este módulo.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | PVP-001 nace de `dev` en `flutter/MobileBaguer`; la rama `feature/PVP-001` la crea `/implementar`. El merge de `feature/rutero-produccion-ajustes` no se hace porque ya está en `dev`. | Terreno §2: 0 commits fuera de `origin/dev` | 2026-12-01 |
| D2 | REQ acotado y nuevo (no hijo), solo en la app: filtro y búsqueda se aplican sobre la bandeja ya cargada, sin cambios en el ERP. | El endpoint no acepta estado ni texto y no pagina; PVP no se entregó como REQ del método | 2026-12-01 |
| D3 | El sheet del filtro muestra una lista fija de estados, aunque alguno tenga 0 recepciones. | Elección del arquitecto | 2026-12-01 |
| D4 | La búsqueda coincide con cualquier parte del nombre del proveedor, la descripción o la factura, sin distinguir mayúsculas ni tildes. «Nombre» es el nombre del proveedor. | La recepción no tiene campo «nombre» propio | 2026-12-01 |
| D5 | La lista fija del sheet es «Todos» más los 6 grupos que ya usa la app para el color del estado: Costo pendiente, Rechazada o devuelta, Pendiente de aprobación, Aprobada completa, Aprobada, En gestión o borrador. Cada recepción cae en su grupo con la misma regla del color. | Los textos exactos del ERP no están en el workspace; un solo criterio para color y filtro | 2026-12-01 |
| D6 | Se elige un solo estado: tocarlo cierra el sheet y filtra; «Todos» quita el filtro; el icono se marca con un filtro activo. | Elección del arquitecto | 2026-12-01 |
| D7 | Filtro y texto de búsqueda se limpian en cada recarga de la bandeja (refrescar, volver de una acción, cambio de rol). | Elección del arquitecto | 2026-12-01 |
| D8 | El campo de búsqueda va fijo arriba de la lista, con el icono del filtro a su derecha, y filtra mientras se escribe. | Mismo patrón de Traslados sin consolidar (CEDI) | 2026-12-01 |
| D9 | Filtro y búsqueda se suman: la lista muestra las recepciones del estado elegido que además coinciden con el texto. Sin resultados, un mensaje lo dice. | Regla más simple | 2026-12-01 |
| D10 | Mockup aprobado: `docs/mockups/PVP-001-filtro-busqueda-recepciones.html`. Incluye el chip «Mostrando: {estado} ✕» bajo el buscador y el contador «N de M» junto al título, ambos solo con filtro o búsqueda activos. | Aprobado tal como está | 2026-12-01 |
| D11 | La tarjeta de recepción no agrega la descripción, aunque la búsqueda coincida en ella; solo resalta el texto buscado en factura y proveedor, como en el mockup. | Elección del arquitecto | 2026-12-01 |
| D12 | Las cantidades del sheet cuentan toda la bandeja sin tener en cuenta el texto buscado; un estado que no cae en ningún grupo solo aparece en «Todos»; buscador y filtro no se muestran mientras carga, con error ni con la bandeja vacía; el resumen no cambia con el filtro. | Reglas del mockup aprobado | 2026-12-01 |
| D13 | Revisa a D7: filtro y texto se limpian al refrescar la bandeja y al cambiar de rol; se mantienen después de una acción (aprobar, rechazar), que solo actualiza esa recepción. | Elección del arquitecto en `/planear` | 2026-12-01 |
