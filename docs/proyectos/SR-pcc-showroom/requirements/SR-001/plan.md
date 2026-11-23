# Plan · SR-001 · Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/SR-001-pcc-corte.html` · **Aprobado:** 2026-11-09
> **Linaje:** `feature/SR-001` nace de `dev` por repo: `flutter/ConnectionAPI` → `origin/dev`, `flutter/MobileBaguer` → `origin/dev` (la copia local de MobileBaguer está en `laura-dev`, que no es la base). Tren: SR-001 → SR-002.
> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Depende de:** ninguna
> **Reparto:** una persona

## Restricciones

- No se modifican `APP_SRPCCCorte` ni `APP_SRPCCCorteCerrado` (ADR-001, D1). No hay SQL en el REQ (D8).
- No se toca `legacy/App` ni `legacy/ApiBaguer`.
- `ProductoController` sigue con solo `[Authorize]` (D7). Ningún endpoint existente de Producto cambia de firma ni de respuesta.
- El selector de fecha compartido conserva su comportamiento actual en Más vendido: la fecha máxima nueva es opcional y por defecto sigue siendo hoy.
- `service_locator.dart` pasa de 2500 líneas: se registra en el bloque de Producto, junto a Cortesías, sin reordenar lo existente.
- Sin funciones fuera de la spec: la tarjeta no tiene tap y no hay detalle.
- Sin secretos de `appsettings.json` en código, logs ni docs.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En Producto aparece el submódulo «PCC Corte» para los usuarios que lo tienen asignado.» | T1 |
| «Al entrar, la pantalla muestra la pestaña «Abiertos» con los proyectos abiertos en corte y el título «Proyectos abiertos en corte (N)».» | T1 |
| «En la pestaña «Cerrados» aparecen «Fecha inicial» y «Fecha final» (por defecto hoy y hoy + 30) y el botón «Consultar», que lista los proyectos cerrados en corte del rango con el título «Proyectos cerrados en corte (N)».» | T2 |
| «Cada tarjeta muestra Descripción, Número de proyecto, Referencia, Unidades a cortar, Días en corte, Marca, Género y Tipo de prenda, sin acciones.» | T1 |
| «Si la fecha inicial es mayor que la final, la app muestra «La fecha desde no puede ser mayor a la fecha hasta.» y no consulta.» | T2 |
| «La pantalla muestra estados de carga, vacío («No hay proyectos en corte», con (0) en el título) y error con el mensaje del servidor y el botón «Reintentar».» | T1 (Abiertos), T2 (Cerrados) |

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | `GET pcc-corte/abiertos` responde 200 con `total` e `items`; en la app, Producto → PCC Corte muestra los abiertos igual que legacy |
| 2 | T2 | — | `GET pcc-corte/cerrados` responde 200 con un rango válido y 400 si `desde > hasta`; en la app, Cerrados lista el rango igual que legacy |

---

### Task 1: PCC Corte con la pestaña Abiertos de punta a punta
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · consulta de solo lectura, patrón establecido
**Qué entrega:** En Producto aparece «PCC Corte». Al abrirlo carga la pestaña «Abiertos» con las tarjetas de los proyectos abiertos en corte y el título «Proyectos abiertos en corte (N)», con N igual al total del servidor. Si no hay datos muestra (0) y «No hay proyectos en corte»; si falla, muestra el mensaje y «Reintentar».
**Files:**
- ConnectionAPI (estructura de la skill `dotnet-sp-endpoint`, que se lee antes de empezar):
  - Create: `Domain/Entities/Producto/PccCorteEntity.cs` — columnas del SP (texto, salvo `Cantidad` int, D10).
  - Create: `Application/DTOs/Producto/PccCorteDTO.cs` — ItemDTO y ResponseDTO con `Items`, `Total` y `Mensaje`; los reusa T2.
  - Create: `Application/Features/Producto/PccCorteAbiertos/{GetPccCorteAbiertosQuery,GetPccCorteAbiertosHandler,GetPccCorteAbiertosValidator}.cs` — mapeo manual en el handler, `Total` = `Cantidad` del primer registro o 0.
  - Modify: `Domain/Interfaces/Producto/IProductoRepository.cs` y `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs` — método de abiertos, Dapper con `CommandType.StoredProcedure` sobre `APP_SRPCCCorte`.
  - Modify: `API/Controllers/ProductoController.cs` — `[HttpGet("pcc-corte/abiertos")]` con `[Authorize]`.
  - La inyección de dependencias ya registra `IProductoRepository`: no se toca.
- MobileBaguer:
  - Create, capa domain: `lib/domain/producto/entities/pcc_corte_entity.dart` (ítem y resultado con total), `interfaces/pcc_corte_repository_interface.dart`, `usecases/consultar_pcc_corte_abiertos_usecase.dart`.
  - Create, capa data: `lib/data/producto/models/pcc_corte_model.dart`, `repositories/pcc_corte_repository_impl.dart`, `source/pcc_corte_api_service.dart`.
  - Create, capa presentation: `lib/presentation/modules/producto/pcc_corte/{bloc/pcc_corte_bloc.dart, bloc/pcc_corte_event.dart, bloc/pcc_corte_state.dart, pages/pcc_corte_page.dart, widgets/pcc_corte_card.dart, widgets/` vistas de vacío, error y carga, y `pcc_corte_exports.dart}`. Se calcan de `producto/cortesias` y del mockup.
  - Modify: `lib/core/constants/api_urls.dart` (`pccCorteAbiertos`), `lib/core/services/modules_service.dart` (`'PCC_COR': '/pcc-corte'` en la sección Producto), `lib/presentation/core/router/app_router.dart` (GoRoute `/pcc-corte` junto a `/cortesias`), `lib/core/di/service_locator.dart` (bloque de Cortesías), `lib/core/config/images/module_images.dart` (imagen de `PCC_COR`).
  - Create: `test/presentation/producto/pcc_corte/pcc_corte_bloc_test.dart`.
**Contrato:**
```
GET api/producto/pcc-corte/abiertos      [Authorize]  → 200
{ "items": [ { "numeroProyecto": "24581", "referencia": "10234-AZ", "descripcion": "Jean slim tiro alto",
               "unidadesCortar": "1250", "diasEnCorte": "3", "marca": "Baguer", "genero": "Mujer", "tipoPrenda": "Jean" } ],
  "total": 12, "mensaje": null }
```
- Vacío: `items: []`, `total: 0` y `mensaje` según la skill. El cliente muestra su propio texto, «No hay proyectos en corte».
- Error: `ProblemDetails` del middleware; el cliente muestra `detail` o un mensaje genérico.
- Pantalla según D4, D6, D12 y D14. La pestaña Cerrados existe en la UI, pero su contenido lo entrega T2: aquí queda deshabilitada o con un placeholder, nunca con datos falsos.
**Costura de prueba:** `pcc_corte_bloc_test.dart` con `bloc_test` y `mocktail` sobre el use case.
- Al iniciar emite carga y luego éxito con los ítems y el total del servidor, aunque difiera del número de ítems (criterio 8).
- Con lista vacía emite vacío con total 0.
- Con error emite error con el mensaje, y reintentar repite la consulta.
ConnectionAPI no tiene proyecto de pruebas: verificación manual.
**Verificación:**
- `dotnet build MobileBaguerAPI.sln` en verde.
- `GET /api/producto/pcc-corte/abiertos` con un token contra dev: 200, y el `total` y los ítems coinciden con `POST ShowRoom/PCCCorte` de legacy en el mismo momento.
- `flutter analyze` sin errores nuevos y `flutter test` en verde.
- En la app, con `PCC_COR` asignado: Producto → PCC Corte muestra los abiertos como el mockup (criterios 1, 2, 6, 7).
- [ ] Hecha · evidencia:
  - Código commiteado: ConnectionAPI `715ad78`, MobileBaguer `97ae5ea2`.
  - `dotnet build` dio 0 errores y `flutter test pcc_corte` 3/3 en verde, ambos corridos por la sesión.
  - Revisión en dos ejes: 0 P0 y 0 P1 aceptados.
  - Pendiente externo: GET contra dev comparado con legacy (OPS-SR-001-2) y pantalla en la app (OPS-SR-001-1).
  - P2 anotados:
    - Números como texto (D10 frente al texto de ADR-001).
    - El refresco concurrente del Bloc admite consultas solapadas (`droppable`).
    - Campo redundante en el handler.
    - Imagen de `PCC_COR` con URL externa provisional.
    - Entidades sin `Equatable`.
    - `test/` está en el `.gitignore` del repo: el test se agregó con `-f`.

### Task 2: Pestaña Cerrados con rango de fechas de punta a punta
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · consulta con validación simple
**Qué entrega:** En la pestaña «Cerrados» aparecen «Fecha inicial» y «Fecha final», por defecto hoy y hoy + 30, y el botón «Consultar». El botón lista los proyectos cerrados en corte del rango con el título «Proyectos cerrados en corte (N)». Si la fecha inicial es mayor que la final, muestra «La fecha desde no puede ser mayor a la fecha hasta.» y no consulta.
**Files:**
- ConnectionAPI:
  - Create: `Application/Features/Producto/PccCorteCerrados/{GetPccCorteCerradosQuery,GetPccCorteCerradosHandler,GetPccCorteCerradosValidator}.cs`. El validator exige `desde` y `hasta`, y que `desde ≤ hasta`. Reusa `PccCorteDTO` y la entidad de T1; si las columnas del SP de cerrados difieren, se crea `PccCorteCerradoEntity.cs`.
  - Modify: `IProductoRepository.cs` y `ProductoRepository.cs` — método de cerrados sobre `APP_SRPCCCorteCerrado` con `fechaInicio` y `fechaFin`, en el orden del SP.
  - Modify: `ProductoController.cs` — `[HttpGet("pcc-corte/cerrados")]` con `[FromQuery] DateTime desde, hasta`.
- MobileBaguer:
  - Create: `lib/domain/producto/usecases/consultar_pcc_corte_cerrados_usecase.dart`.
  - Modify: interfaz, implementación del repositorio y `pcc_corte_api_service.dart` (consulta de cerrados); `api_urls.dart` (`pccCorteCerrados`); el bloc (eventos de pestaña, fechas y consulta de cerrados); `pcc_corte_page.dart` (contenido de Cerrados); `service_locator.dart` (use case nuevo).
  - Modify: `lib/presentation/modules/producto/mas_vendido/widgets/fecha_selector.dart` — parámetro opcional `lastDate`, por defecto hoy (D13). Más vendido no cambia.
  - Modify: `test/presentation/producto/pcc_corte/pcc_corte_bloc_test.dart`.
**Contrato:**
```
GET api/producto/pcc-corte/cerrados?desde=2026-10-01&hasta=2026-10-31   [Authorize]
→ 200 con la misma forma que abiertos
→ 400 ProblemDetails si falta una fecha o desde > hasta
```
- El cliente valida antes de llamar y muestra el mensaje literal de la spec.
- Fechas por defecto: hoy y hoy + 30 (D5), en formato dd/MM/yyyy (D12).
**Costura de prueba:** `pcc_corte_bloc_test.dart`.
- Con las fechas 15/11/2026 y 10/11/2026 emite el error de validación y el use case de cerrados no se llama (criterio 5).
- Con un rango válido llama al use case con esas fechas y emite éxito con el total del servidor.
- El estado inicial de Cerrados trae hoy y hoy + 30 (criterio 4).
**Verificación:**
- `dotnet build` en verde.
- `GET .../cerrados?desde=2026-10-01&hasta=2026-10-31`: 200, y los ítems y el `total` coinciden con `POST ShowRoom/PCCCorteCerrados` de legacy para el mismo rango (criterio 3).
- `GET .../cerrados?desde=2026-11-15&hasta=2026-11-10`: 400.
- `flutter analyze` y `flutter test` en verde.
- En la app: Cerrados con las fechas por defecto, el selector deja escoger una fecha futura y Más vendido sigue sin dejarlo.
- [ ] Hecha · evidencia:
  - Código commiteado: ConnectionAPI `bf5c25c`, MobileBaguer `4c5a7d87`.
  - `dotnet build` dio 0 errores y `flutter test` 10/10 en verde, ambos corridos por la sesión.
  - Revisión en dos ejes con 2 P1 corregidos: fechas con `InvariantCulture`, y «Reintentar» repite el rango de la consulta que falló, con un test que reportó rojo primero.
  - Pendiente externo:
    - GET y 400 contra dev comparados con legacy.
    - Nombres reales de los parámetros del SP: Dapper enlaza por nombre `@fechaInicio`/`@fechaFin`, y legacy pasaba por posición.
    - Pantalla en la app.
  - P2 anotados:
    - Fecha máxima del selector en hoy + 365, como número mágico.
    - Doble toque en Consultar sin `droppable`.
    - Mapeo duplicado entre los handlers de abiertos y cerrados.
    - SnackBar copiado del patrón del módulo.
    - `skip: 3` frágil en un test.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-SR-001-1 | Dar de alta el submódulo `PCC_COR` bajo Producto y asignarlo a los usuarios | arquitecto | antes de probar la app (T1) y antes del deploy |
| OPS-SR-001-2 | Confirmar con `sp_helptext` que `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado` existen en la base que usa ConnectionAPI, y pasar sus columnas | arquitecto | antes de T1 |

## Riesgos residuales

- **Cuerpo de los SP sin leer.** Si las columnas difieren del legacy (`SRPCCCorteEntity`), la entidad se ajusta. Si el SP de cerrados usa otros nombres de parámetros, se respeta su orden.
- **Pruebas en ConnectionAPI.** No hay proyecto de pruebas, así que el backend queda verificado solo con requests manuales.
- **Envoltorio de respuesta.** No es uniforme en Producto. Se adopta el de la skill (`Items`, `Mensaje`) más `Total`, que solo consume esta pantalla.
