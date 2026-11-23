# SR-001 · Brainstorming — Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter

> **Fecha:** 2026-11-09 · **Tamaño:** arquitectónico (submódulo nuevo con endpoints en dos repos) · **Nace de:** `dev` (ConnectionAPI y MobileBaguer)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «Necesito que analices como esta construido el modulo de PCC Corte en la app de legacy de xamarin con su implementacion en front App y backend ApiBaguer, y que esa misma logica te la lleves a mi app de flutter mobileBaguer y mi backend de connectionAPI, en el backend recuerda seguir con la estructura de la skill dotnet-sp-endpoint y Clean Architecture + CQRS + MediatR + Dapper. Y en la app de flutter debe quedar con la arquitectua de domain data y presentation. yo no conozco el funcionamiento del modulo entonces debes mapear lo que tiene y llevarlo tal cual, en la app de baguer el codigo e la base de datos del modulo va a ser PCC_COR y estara dentro del modulo de Producto» — Laura Lopez, `/roadmap SR-01`, 2026-11-09. Bloque SR-001 de `../../roadmap.md`.

## 2. Terreno verificado

- Legacy: una pantalla de solo lectura, «Producciones en Corte». Al entrar carga los abiertos (`POST ShowRoom/PCCCorte` → `APP_SRPCCCorte`, sin parámetros). El botón de cerrados pide un rango de fechas (`POST ShowRoom/PCCCorteCerrados` → `APP_SRPCCCorteCerrado(fechaInicio, fechaFin)`). Cada tarjeta trae 8 campos y el título usa el total de `Cantidad` de la fila 0. Detalle en `docs/contexto/PCC_COR.md`.
- Validación en el cliente: la fecha desde no puede ser mayor que la fecha hasta. El rango por defecto es de hoy a hoy + 30 días.
- En Flutter y ConnectionAPI no existe nada del módulo. El patrón de Producto y la skill `dotnet-sp-endpoint` están resumidos en el mapa.
- ConnectionAPI (`dev`, pull hecho): Producto solo usa `[Authorize]`, sin `IValidadorPermisos`. Las consultas con fechas son GET con query (`mas-vendidos`). No hay proyecto de pruebas.
- Los submódulos salen del SP `Mobile_ObtenerPermisosUsuarioLogin`, sobre las tablas `Mobile_APP_Submodulos` y `Mobile_APP_UsuarioSubmodulos`. Los ids de Producto en el cliente tienen la forma `PROD_XXXX`.
- MobileBaguer: la plantilla más cercana es `producto/cortesias`, con pestañas de filtro, tarjeta y vistas de vacío, error y carga propias. No hay selector de rango compartido: se usa `showDatePicker` suelto, como en `mas_vendido/fecha_selector`. No hay tests de Producto.
- Acceso a datos: no hay credencial propia del agente. Los cuerpos de los SP no están en ningún repo.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | Cuerpo de los SP: tipos reales, tablas y qué significa abierto o cerrado | resuelta en D10 para la spec; se verifica con `sp_helptext` al implementar |
| 2 | Alta de `PCC_COR` como submódulo y permiso en la BD | resuelta en D8 |
| 3 | Si el endpoint nuevo valida el permiso o solo el token | resuelta en D7 |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Se reusan `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado` sin modificarlos | ADR-001 del proyecto | 2026-11-09 |
| D2 | El submódulo vive en Producto con el código `PCC_COR` | ADR-002 del proyecto y el encargo | 2026-11-09 |
| D3 | Se copia la misma lógica (campos, validación, consultas) con la interfaz de MobileBaguer, sin funciones nuevas | Decisión de alcance del roadmap | 2026-11-09 |
| D4 | Una pantalla con un selector Abiertos / Cerrados. Abiertos carga al entrar. Las fechas y el botón Consultar solo aparecen en Cerrados | En legacy las fechas no afectan a los abiertos; así no confunden | 2026-11-09 |
| D5 | El rango por defecto de Cerrados es de hoy a hoy + 30 días, igual que legacy | Paridad; se anota como posible ajuste futuro | 2026-11-09 |
| D6 | El total del título es el `Cantidad` del primer registro que devuelve el SP. Con la lista vacía se muestra (0) y «No hay proyectos en corte» | Paridad con el cálculo del SP | 2026-11-09 |
| D7 | Los endpoints nuevos validan solo el token (`[Authorize]`), sin `IValidadorPermisos` | Así está todo Producto en ConnectionAPI; el menú de Flutter solo muestra los submódulos asignados | 2026-11-09 |
| D8 | Sin SQL en el REQ: los SP ya están publicados en la BD compartida, y el arquitecto da de alta `PCC_COR` y lo asigna a mano al desplegar | Decisión del arquitecto | 2026-11-09 |
| D9 | `feature/SR-001` nace de `dev` en los dos repos | Rama principal del inventario; `laura-dev` no entra | 2026-11-09 |
| D10 | Los campos de la tarjeta se manejan como texto, igual que la entidad legacy. Solo `Cantidad` es entero | Paridad; el cuerpo del SP no se pudo leer (acceso a datos no disponible) | 2026-11-09 |
| D12 | Las fechas se muestran en formato dd/MM/yyyy, como el resto de Producto en Flutter | Decisión del arquitecto; consistencia con Más vendido | 2026-11-09 |
| D13 | En esta pantalla, el selector de fecha permite fechas futuras | El rango por defecto (D5) llega a hoy + 30, y el selector actual no deja pasar de hoy | 2026-11-09 |
| D14 | El mockup `docs/mockups/SR-001-pcc-corte.html` es el contrato visual, aprobado | Aprobado por el arquitecto | 2026-11-09 |
| D11 | Las dos consultas son GET en `ProductoController`: abiertos sin parámetros y cerrados con `desde` y `hasta` en la URL | Patrón de `mas-vendidos` y de la skill `dotnet-sp-endpoint` (GET para consultas) | 2026-11-09 |
