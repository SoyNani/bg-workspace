# PVP-001: PVP: filtrar por estado y buscar en el listado de recepciones

> **Repos:** `flutter/MobileBaguer` · **Autor:** Laura L · **Fecha:** 2026-12-01 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/PVP-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.
> **Mockup aprobado:** [`docs/mockups/PVP-001-filtro-busqueda-recepciones.html`](../../mockups/PVP-001-filtro-busqueda-recepciones.html)

## 1. Resumen

En la pantalla «Aprobación de PVP» de la app Baguer, el empleado ve en una sola lista todas las recepciones de su bandeja para el rol activo. No tiene cómo quedarse solo con las de un estado, por ejemplo las pendientes de aprobación, ni cómo encontrar una recepción por proveedor, descripción o factura. Para ubicarla tiene que recorrer la lista completa.

La pantalla suma una fila fija sobre la lista con un campo de búsqueda y un icono de filtro. El icono abre un sheet con los estados. Filtro y búsqueda trabajan sobre la bandeja que ya cargó la app: el servicio del ERP que la entrega solo recibe usuario, rol y recepción, no pagina y su código no está en el workspace (D2). Los estados del sheet son los 6 grupos que la app ya usa para el color del estado, así color y filtro siguen la misma regla (D5).

## 2. Resultado esperado

- [ ] Sobre la lista de recepciones hay una fila fija con el campo «Buscar proveedor, descripción o factura» y, a su derecha, el icono de filtro.
- [ ] Al escribir, la lista muestra solo las recepciones cuyo proveedor, descripción o factura contienen el texto, sin distinguir mayúsculas ni tildes. La «x» del campo borra el texto.
- [ ] El icono de filtro abre un sheet con «Todos» y los 6 estados: Costo pendiente, Rechazada o devuelta, Pendiente de aprobación, Aprobada completa, Aprobada y En gestión o borrador. Cada estado muestra su cantidad de recepciones, aunque sea 0.
- [ ] Al tocar un estado, el sheet se cierra y la lista muestra solo las recepciones de ese estado. «Todos» quita el filtro. Con un filtro activo, el icono se ve marcado.
- [ ] Con filtro o búsqueda activos aparecen el chip «Mostrando: {estado} ✕», que quita el filtro, y el contador «N de M» junto al título «Recepciones».
- [ ] Si el filtro y la búsqueda no dejan ninguna recepción, la pantalla lo dice y ofrece «Limpiar búsqueda y filtro».
- [ ] Al refrescar la bandeja o cambiar de rol, el filtro y el texto vuelven a cero. Después de aprobar o rechazar una recepción se mantienen (D13).

## 3. Criterios de aceptación

1. Dada una bandeja con 8 recepciones, de las cuales 2 son «Aprobada», cuando el empleado elige «Aprobada» en el sheet, entonces la lista muestra esas 2, el icono queda marcado y el contador dice «2 de 8».
2. Dada esa bandeja, cuando el empleado escribe «NIKE» y una recepción tiene la descripción «Tenis Nike Court Vision hombre», entonces esa recepción aparece en la lista.
3. Dado el texto «bucaramanga» y el proveedor «Calzado Bucaramanga Moda S.A.S.», la recepción aparece; con «pacifico» aparece la de «Importadora Pacífico S.A.S.» (sin tildes).
4. Dado el filtro «Aprobada» y el texto «nike», la lista muestra solo las recepciones aprobadas que contienen «nike».
5. Dada una bandeja sin recepciones «En gestión o borrador», el sheet muestra ese estado con 0.
6. Dado el texto «nike» escrito en el buscador, las cantidades del sheet no cambian: cuentan toda la bandeja.
7. Dada una recepción cuyo estado no cae en ningún grupo, aparece solo con «Todos».
8. Dado un filtro activo, cuando el empleado cambia de rol o refresca la bandeja, la lista vuelve a mostrar todo y el campo queda vacío.
9. Dado un filtro activo, cuando el empleado aprueba una recepción y vuelve a la lista, el filtro y el texto siguen aplicados.
10. Mientras la bandeja carga, si falla o si está vacía, la fila de búsqueda y filtro no se muestra.
11. Dado el filtro «Aprobada» y el texto «botín» sin coincidencias, la pantalla muestra el mensaje de sin resultados y «Limpiar búsqueda y filtro» devuelve la lista completa.

## 4. Alcance

**Incluido:** buscador, icono de filtro con sheet de estados, chip «Mostrando», contador «N de M» y estado sin resultados en la pantalla principal de PVP.
**Excluido:** cambios al servicio del ERP (no admite parámetros, D2); mostrar la descripción en la tarjeta (decisión del arquitecto, D11); filtros en el detalle de la factura (no pedido); `legacy/App` (no tiene el módulo).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Nace de `dev`; `feature/PVP-001` la crea `/implementar`; no se mergea `feature/rutero-produccion-ajustes` porque ya está en `dev`. | Worktree desde `origin/dev` |
| D2 | Acotado, REQ nuevo, solo app: filtro y búsqueda sobre la bandeja ya cargada, sin cambios en el ERP. | Filtrado en el estado de la pantalla; sin llamadas nuevas |
| D3 | El sheet muestra una lista fija de estados, aunque alguno tenga 0. | Los grupos no salen de los datos |
| D4 | La búsqueda coincide con cualquier parte del proveedor, la descripción o la factura, sin mayúsculas ni tildes. | Normalización de texto antes de comparar |
| D5 | Lista fija = «Todos» + los 6 grupos del color del estado, con la misma regla. | Una sola función de agrupación para color y filtro |
| D6 | Un solo estado a la vez; tocarlo cierra el sheet; «Todos» quita el filtro; icono marcado con filtro activo. | Selección única |
| D7 | Filtro y texto se limpian en cada recarga de la bandeja. | Reiniciar al cargar y al cambiar de rol |
| D8 | Buscador fijo arriba de la lista con el icono a la derecha; filtra mientras se escribe. | Cabecera fija sobre la lista |
| D9 | Filtro y búsqueda se suman; sin resultados, un mensaje lo dice. | Condición Y; estado vacío con acción de limpiar |
| D10 | Mockup aprobado, con chip «Mostrando» y contador «N de M». | Fuente de verdad visual |
| D11 | La tarjeta no agrega la descripción; solo resalta el texto buscado en factura y proveedor. | Resaltado en la tarjeta existente |
| D12 | Cantidades del sheet sobre toda la bandeja; estado sin grupo solo en «Todos»; sin fila de búsqueda en carga, error o bandeja vacía; el resumen no cambia con el filtro. | Conteo sobre la bandeja completa |
| D13 | Revisa a D7: se limpian al refrescar y al cambiar de rol; se mantienen después de una acción. | No reiniciar el filtro cuando una acción termina |

## 6. Contratos

Sin contratos nuevos ni modificados. La pantalla sigue consumiendo la bandeja del ERP (GET `ComprasRecepcionApp/bandeja` con `usuario`, `rol`, `idCompra`) tal como hoy. Los campos que usa este REQ ya llegan en cada recepción: `nombreProveedor`, `descripcion`, `factura`, `estadoNombre`.

| Qué | Repo | Cambio |
|---|---|---|
| Pantalla «Aprobación de PVP» | `flutter/MobileBaguer` | modificado: buscador, filtro por estado, chip, contador y estado sin resultados |

## 7. Despliegue

**Linaje:** `feature/PVP-001` nace de `dev` porque el módulo PVP y `feature/rutero-produccion-ajustes` ya están ahí (D1). Tren: —.
**SQL / DDL:** sin SQL.
**Pre-requisitos operativos:** ninguno.
**Orden de deploy entre repos:** un solo repo.

## 8. Dependencias y deuda

- **Depende de:** nada sin desplegar.
- **Toca lo mismo que:** ningún REQ vivo documentado toca la pantalla de PVP.
- **Deuda documentada:** los grupos de estado salen de subcadenas del texto libre que manda el ERP. Si el ERP agrega un estado que no cae en ningún grupo, solo se ve con «Todos» hasta ajustar la regla (D5, D12).

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-12-01 |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
