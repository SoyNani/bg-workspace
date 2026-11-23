# AC-001-1 · Brainstorming — Logs de inactivación: filtrar por estado de gestión

> **Fecha:** 2026-11-18 · **Tamaño:** acotado · **Nace de:** `feature/AC-001` (no está en `origin/dev` ni en `origin/main`, verificado con merge-base el 2026-11-18)
> Registro de la entrevista. La spec lo referencia; no lo repite.
> **Padre:** [`AC-001`](../AC-001/spec.md), que excluyó el «filtro por estado (valores desconocidos)» en §4.

## 1. Idea verbatim

> «perfecto ahora quiero que en os logs de inactivacion agergues la funcionalidad de poder filtrar por el estado de la gestion, los que estan Sin gestión, ERP, APP» — arquitecto, 2026-11-18.
> Invocación: `/iniciar AC-001-1 filtrar logs por estado de gestión: Sin gestión, ERP, APP`.

## 2. Terreno verificado

- **Linaje:** `origin/feature/AC-001` @ `47240103` no es ancestro de `origin/dev` ni de `origin/main` (`merge-base --is-ancestor`, exit 1). Después del fix del permiso (`d5146411`) hay 4 fixes del arquitecto: `23f1d952`, `67343d96`, `7a0cae47` y `47240103`.
- **Estado en la tarjeta hoy** (`act_con_logs_page.dart:422-433`, en `47240103`): `estadoGestion` con `trim`; si es nulo o vacío muestra «Sin gestión» con la barra lateral en `info200`, y si no, el texto tal como llega («ERP», «APP») con la barra en `brand400`. La fila «Estado gestión: …» siempre se ve. Esto ya revisa D9 y D12 del padre.
- **Literales de la API sin confirmar:** el texto del SP `APP_GetLogInactivacionesByFecha` no está en el repo y no hay acceso documentado a la base (AGENTS.md:101 es una plantilla). En la API, `EstadoGestion` es `string?` (`LogInactivacionEntity.cs:18`). El fix `23f1d952` trataba una «G» como Gestionado y el `47240103` lo quitó.
- **Vista:** `StatefulWidget` sin bloc, con `_todos`, `_filtrados` y búsqueda local `_aplicarFiltro` (NIT, nombre, código, centro). El contador «{n} de {total} registros» y, arriba, los chips Desde/Hasta, ↻ y el buscador.
- **Patrones de chips:** `sync_bd_tiendas/widgets/filtro_chip.dart:21` (`ChoiceChip` de selección única con «Etiqueta (total)», `brand400`); `salas_juntas/widgets/chips_salas.dart:32-44` (`FilterChip` múltiple con «Todas»); `gastos_page.dart:952-1011` (toggles propios).

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | ¿Selección única o múltiple? | resuelta en D2 |
| 2 | ¿Opciones fijas o salen de los datos? | resuelta en D3 |
| 3 | Literales exactos de `estadoGestion` en el SP | abierta: el SP no está en el repo; D3 la vuelve tolerante |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | REQ hijo de AC-001, acotado, nace de `feature/AC-001` | Agrega un resultado a lo entregado; el padre no está en `dev` ni en `main` (regla §REQ hijo, sin pregunta) | 2026-11-18 |
| D2 | Selección única: chips Todos · Sin gestión · ERP · APP, con Todos por defecto | El arquitecto eligió la opción recomendada; mismo patrón que `filtro_chip.dart` | 2026-11-18 |
| D3 | Opciones fijas. Comparación sin distinguir mayúsculas ni espacios; nulo o vacío cuenta como Sin gestión; un valor desconocido solo se ve en Todos | Los valores de la API no están documentados; la lista no cambia con el rango | 2026-11-18 |
| D4 | Cada chip muestra su conteo sobre lo cargado, sin aplicar la búsqueda de texto: «ERP (10)» | Elegido por el arquitecto | 2026-11-18 |
| D5 | El estado elegido se mantiene al cambiar Desde/Hasta o al tocar ↻, y se combina con la búsqueda en el contador «{n} de {total} registros» | Igual que la búsqueda de texto hoy | 2026-11-18 |
| D6 | Revisada por D8. Los chips de estado van en una fila horizontal debajo del buscador y encima del contador | Elegido por el arquitecto con la vista previa | 2026-11-18 |
| D7 | Sin entrada de glosario para los estados de gestión | El arquitecto: «no es necesario que lo sepas, el glosario no va a estar visible» | 2026-11-18 |
| D8 | Revisa a D6. El filtro es un ícono a la derecha del buscador que abre una hoja inferior «Estado de gestión» con Todos, Sin gestión, ERP y APP, cada uno con su conteo. Elegir una opción cierra la hoja y filtra; tocar fuera cierra sin cambiar nada. Con un estado distinto de Todos, el ícono queda verde lima con un punto. En carga, vacío y error, el ícono queda apagado | El arquitecto pidió el ícono y aprobó la variante A del mockup | 2026-11-18 |
