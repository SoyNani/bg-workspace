# Plan · SR-002 · Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/SR-002-pcc-op-por-cerrar.html` · **Aprobado:** 2026-11-09
> **Linaje:** `feature/SR-002` nace de `feature/SR-001` por repo: `flutter/ConnectionAPI` → `feature/SR-001` (sus commits ya están en `origin/dev`), `flutter/MobileBaguer` → `feature/SR-001` (local en `worktrees/SR-001/flutter/MobileBaguer`, HEAD `6fd67051`, todavía sin push). Tren: SR-001 → SR-002.
> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Depende de:** SR-001 (sin desplegar)
> **Reparto:** una persona

## Restricciones

- No se modifican `APP_SRCerrarOP` ni `APP_SRCerrarOPResumen` (ADR-001). No hay SQL en el REQ (D13).
- No se toca `legacy/App` ni `legacy/ApiBaguer`.
- `ProductoController` sigue con solo `[Authorize]` (D13). Ningún endpoint existente de Producto cambia de firma ni de respuesta. Los de marcas, géneros y tipos de prenda se reusan tal cual (D12).
- Cierres OP y PCC Corte quedan visual y funcionalmente iguales después del prefactor de T1. El bottom sheet duplicado en `surtido_page.dart` no se toca.
- El selector de fecha se usa con su fecha máxima por defecto, que es hoy (D14).
- La tarjeta no tiene tap ni acciones y no muestra Código, Proyecto, UndsCerradas ni DiasAtraso (D9). El Resumen no tiene totales (D15).
- Los textos de validación son los literales de legacy (D11).
- No van secretos de `appsettings.json` en código, logs ni docs.
- `service_locator.dart` se registra en el bloque de Producto, junto a PCC Corte, sin reordenar lo existente.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En Producto aparece el submódulo «PCC Op por Cerrar» para los usuarios que lo tienen asignado.» | T2 |
| «La pantalla muestra los filtros «Fecha inicial» y «Fecha final» (por defecto hoy − 1 año y hoy), «Marca», «Género» y «Tipo de prenda» (por defecto «Todas», con búsqueda) y el botón «Consultar». Antes de consultar se ve un estado inicial.» | T1 (selector con búsqueda), T2 |
| «Al tocar «Consultar», los filtros se pliegan en una barra «N OP encontradas» con el botón «Filtros», que los vuelve a abrir.» | T2 |
| «La pestaña «OP» muestra una tarjeta por OP con Foto, Costo OP, Presu OP, Programadas, Fecha cierre, Prórroga, Marca y nombre de la referencia, sin acciones.» | T2 |
| «La pestaña «Resumen» muestra la tabla con Marca, Tipo prenda, Unid. prod. y Ref., sin totales.» | T3 |
| «Si la fecha inicial es mayor que la final, la app muestra «La fecha inicial no debe ser menor.» y no consulta.» | T2 |
| «La pantalla muestra los estados de carga, vacío («No hay OP por cerrar») y error, este con el mensaje del servidor y el botón «Reintentar».» | T1 (error configurable), T2 |

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | `flutter test` en verde; Cierres OP y PCC Corte se ven iguales que antes |
| 2 | T2 | — | `GET pcc-op-por-cerrar` responde 200 con `items` y 400 si `desde > hasta`; en la app, la pestaña OP coincide con legacy para el mismo rango |
| 3 | T3 | — | La respuesta trae `resumen`; la pestaña Resumen coincide con la tabla de legacy |

---

### Task 1: Prefactor del selector con búsqueda y de la vista de error
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · refactor mecánico de widgets
**Qué entrega:** El selector con búsqueda en bottom sheet de Cierres OP pasa a ser un widget compartido, y Cierres OP lo sigue usando sin cambios visibles. La vista de error de PCC Corte recibe el título por parámetro y PCC Corte sigue mostrando «Error al cargar proyectos».
**Files:**
- Create: `lib/presentation/modules/producto/shared/widgets/searchable_bottom_sheet.dart` (o la carpeta compartida que ya use Producto; el ejecutor la confirma). Es el bottom sheet con búsqueda que hoy es privado (`_SearchableBottomSheet`, `cierre_op_page.dart` l.869). Admite una opción fija arriba de la lista («Todas»).
- Modify: `lib/presentation/modules/pcc/cierresOP/pages/cierre_op_page.dart`: usa el widget compartido y borra la clase privada.
- Modify: `lib/presentation/modules/producto/pcc_corte/widgets/pcc_corte_error_view.dart`: el título es parámetro y por defecto sigue siendo el actual. Si la vista vacía no se puede parametrizar también, que el ejecutor lo diga.
- Create: `test/presentation/producto/shared/searchable_bottom_sheet_test.dart`. `test/` está en el `.gitignore`, así que se agrega con `-f`.
**Contrato:**
- La opción fija arriba es opcional. Sin ella, el comportamiento es idéntico al de Cierres OP de hoy: filtra por texto y devuelve el valor elegido.
- La API pública de `PccCorteErrorView` sigue siendo compatible.
**Costura de prueba:** widget test del bottom sheet. Escribir texto filtra la lista; tocar un ítem lo devuelve; con la opción fija, «Todas» aparece primero y se devuelve. Los tests existentes de PCC Corte siguen en verde.
**Verificación:** `flutter test` en verde y `flutter analyze` sin errores nuevos en los archivos tocados.
- [x] Hecha · evidencia: MobileBaguer `d56793db`; `flutter test` 21/21 y `flutter analyze` sin errores ni warnings nuevos, corridos por la sesión. Revisión: un P1 corregido con test que primero falló («Todas» se filtra con el buscador, como en el mockup). P2 anotados: nombres que mezclan inglés y español, widget en `producto/shared` en vez de `presentation/shared`, sin `didUpdateWidget`, cobertura de tests y el duplicado en `surtido_page.dart`. Pendiente para R6: ver Cierres OP en la app (verificación visual sin sesión).

### Task 2: PCC Op por Cerrar con la pestaña OP de punta a punta
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** opus · traducción de «Todas», estado con plegado, validación y reintento
**Qué entrega:**
- En Producto aparece «PCC Op por Cerrar». La pantalla abre con fechas de hoy − 1 año a hoy y los filtros en «Todas», sin consultar.
- Al tocar «Consultar», los filtros se pliegan en «N OP encontradas» y la pestaña «OP» muestra una tarjeta por OP como en legacy.
- Si la fecha inicial es mayor, muestra «La fecha inicial no debe ser menor.». Hay estados de carga, vacío y error con «Reintentar».
**Files:**
- ConnectionAPI (estructura de la skill `dotnet-sp-endpoint`, que se lee antes de empezar):
  - Create: `Domain/Entities/Producto/PccOpPorCerrarEntity.cs`, con las columnas de `APP_SRCerrarOP` (spec §6).
  - Create: `Application/DTOs/Producto/PccOpPorCerrarDTO.cs`, con ItemDTO y ResponseDTO (`Items`, `Resumen` vacío hasta T3, `Mensaje`). `CostoPressupuesto` del SP se expone como `costoPresupuesto`.
  - Create: `Application/Features/Producto/PccOpPorCerrar/{GetPccOpPorCerrarQuery,GetPccOpPorCerrarHandler,GetPccOpPorCerrarValidator}.cs`. El validador pide las dos fechas y `desde ≤ hasta`.
  - Modify: `Domain/Interfaces/Producto/IProductoRepository.cs` y `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs`. Llaman a `APP_SRCerrarOP` con Dapper y `CommandType.StoredProcedure`. Las fechas van como texto `yyyy-MM-dd` con `CultureInfo.InvariantCulture`, como en SR-001 T2. Un filtro nulo o vacío pasa `**TODAS**`.
  - Modify: `API/Controllers/ProductoController.cs`, con `[HttpGet("pcc-op-por-cerrar")]` y `[FromQuery]` para desde, hasta, marca, genero y tipoPrenda.
- MobileBaguer:
  - Create, capa domain: `lib/domain/producto/entities/pcc_op_por_cerrar_entity.dart`, `interfaces/pcc_op_por_cerrar_repository_interface.dart` y `usecases/consultar_pcc_op_por_cerrar_usecase.dart`.
  - Create, capa data: `lib/data/producto/models/pcc_op_por_cerrar_model.dart`, `repositories/pcc_op_por_cerrar_repository_impl.dart` y `source/pcc_op_por_cerrar_api_service.dart`.
  - Create, capa presentation: `lib/presentation/modules/producto/pcc_op_por_cerrar/`, con bloc/event/state, la página, los filtros plegables, la tarjeta, el shimmer con bloque de foto y los exports. Usa el bottom sheet de T1, `FechaSelector` y `FiltrosBloc` de `mas_vendido` para las opciones, y las vistas vacío/error de PCC Corte o sus equivalentes.
  - Modify:
    - `lib/core/constants/api_urls.dart`: `pccOpPorCerrar`.
    - `lib/core/services/modules_service.dart`: `'PCC_OPC': '/pcc-op-por-cerrar'`.
    - `lib/presentation/core/router/app_router.dart`: la GoRoute.
    - `lib/core/di/service_locator.dart`: el registro.
    - `lib/core/config/images/module_images.dart`: la imagen de `PCC_OPC`.
  - Create: `test/presentation/producto/pcc_op_por_cerrar/pcc_op_por_cerrar_bloc_test.dart`, agregado con `-f`.
**Contrato:**
```
GET api/producto/pcc-op-por-cerrar?desde=2026-10-01&hasta=2026-10-31[&marca=Baguer][&genero=…][&tipoPrenda=…]   [Authorize]
200 → { "items": [ { "codigo": "OP-24581", "nombreRef": "Jean slim tiro alto", "marca": "Baguer", "undsCerradas": 0,
        "foto": "https://…", "fechaCierre": "2026-10-15T00:00:00", "diasAtraso": 3, "programadas": 1250,
        "costoCierre": 18450000, "proyecto": 24581, "costoPresupuesto": 17900000, "prorroga": "Sin prórroga" } ],
        "resumen": [], "mensaje": null }
400 → desde o hasta ausentes, o desde > hasta
SP: APP_SRCerrarOP @fechaDesde, @fechaHasta, @marca, @genero, @tipoPrenda (nombres a confirmar en OPS-SR-002-2)
```
- Con «Todas», el cliente omite el parámetro (D8).
- «N» es `items.length` (D16).
- Costos con `NumberFormat` es_CO, `$` y sin decimales (D14).
- Fecha cierre en dd/MM/yyyy.
- Reintentar repite la última consulta con sus filtros.
- La pantalla no consulta al entrar (D10).
**Costura de prueba:** test de bloc con el caso de uso simulado y un reloj inyectable. Verifica:
- Estado inicial sin llamada y con los valores por defecto.
- Desde > hasta: emite el error de validación y no llama.
- Consulta con «Todas»: los filtros llegan nulos al caso de uso.
- Éxito: plegado y conteo.
- Vacío.
- Error y Reintentar con los mismos filtros.

Backend sin harness: verificación por request.
**Verificación:**
- `dotnet build MobileBaguerAPI.sln` sin errores y `flutter test` en verde.
- Request a dev: 200 con `items`, y 400 con `desde=2026-11-15&hasta=2026-11-10`.
- Comparar con legacy `ShowRoom/InformePCC` para el mismo rango y filtros, incluido el conteo de OP (riesgo de filas con el mismo `Codigo`).
- Ver la pantalla a 390 px junto al mockup.
- [x] Hecha (sin verificación externa, por instrucción del arquitecto, 2026-11-09) · evidencia (parcial):
  - Código: ConnectionAPI `b402fb9`, MobileBaguer `e122a471`. `dotnet build` 0 errores; `flutter test` 37/37 y `flutter analyze` limpio en el módulo, corridos por la sesión.
  - Revisión, dos correcciones con test que primero falló: no se consulta otra vez mientras carga, y `FechaCierre` acepta nulo en el backend.
  - P1 bajados a verificación (OPS-SR-002-2): los nombres de los parámetros Dapper y si los costos son `double` o `decimal`.
  - P2 anotados:
    - Duplicación con `pcc_corte` (tabs, shimmer, SnackBar, helpers del modelo), para extraer luego.
    - Las vistas `PccCorte*` se usan desde otro submódulo.
    - Data clump de los cinco filtros.
    - `Resumen` como `List<object>` hasta T3.
    - `string marca = null` en el controller frente a `string?`.
    - La línea de error de las opciones de filtros no está en el mockup; se mantiene por resiliencia.
    - `mensaje` = «Sin resultados», como en SR-001.
    - La imagen del módulo es provisional.
  - Falta: `sp_helptext`, el request a dev (200 y 400), comparar con legacy y la pantalla a 390 px.

### Task 3: Pestaña Resumen de punta a punta
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T2
**Ejecutor:** sonnet · se suma a un patrón ya hecho
**Qué entrega:** La misma consulta trae ahora el resumen. La pestaña «Resumen» muestra la tabla con Marca, Tipo prenda, Unid. prod. y Ref. tal como llega del servidor, sin totales y con las columnas del mockup.
**Files:**
- ConnectionAPI:
  - Create: `Domain/Entities/Producto/PccOpPorCerrarResumenEntity.cs`, con todo en string.
  - Modify: `PccOpPorCerrarDTO.cs`, con el ResumenDTO.
  - Modify: el handler de T2, para llenar `Resumen`.
  - Modify: `IProductoRepository.cs` y `ProductoRepository.cs`, con la llamada a `APP_SRCerrarOPResumen` con los mismos parámetros.
- MobileBaguer:
  - Modify: entidad, modelo y repositorio de T2, para que incluyan el resumen.
  - Create: `lib/presentation/modules/producto/pcc_op_por_cerrar/widgets/pcc_op_resumen_table.dart`.
  - Modify: la página, para la pestaña.
  - Modify: el test del bloc.
**Contrato:**
- `resumen: [ { "marca": "Baguer", "tipoPrenda": "Jean", "undsProducir": "1250", "ref": "8" } ]`.
- Los dos SP corren en la misma petición con los mismos parámetros: primero el resumen y después el detalle, como en legacy.
- Si los dos vienen vacíos, se muestra «No hay OP por cerrar».
- «Unid. prod.» va como texto (D17).
- Columnas fijas de 84 / resto / 76 / 44 px, números a la derecha y filas alternadas.
**Costura de prueba:** test de bloc. El resumen llega al estado de éxito y el vacío se da solo cuando las dos listas están vacías.
**Verificación:** `dotnet build` y `flutter test` en verde. El request a dev trae `resumen`. La pestaña Resumen coincide con la tabla RESUMEN de legacy para el mismo rango.
- [x] Hecha (sin verificación externa, por instrucción del arquitecto, 2026-11-09) · evidencia: parcial y sobre T2, que tampoco está verificada.
  - Código: ConnectionAPI `91637d0`, MobileBaguer `297b684f`. `dotnet build` 0 errores; `flutter test` 50/50, corrido por la sesión.
  - Revisión sin P0 ni P1 de código. El P1 de tests ignorados se resolvió con `add -f`.
  - Decisión del ejecutor: con resumen y sin OP, la pestaña OP muestra vacío y la barra dice «0 OP encontradas». El mockup no lo cubre.
  - P2 anotados:
    - `Id` sin uso en `PccOpPorCerrarResumenEntity`.
    - `ParametrosPccOpPorCerrar` devuelve `object` y supone parámetros iguales en los dos SP.
    - La regla «Resumen solo con éxito» está duplicada en bloc y página.
    - Comentarios con el nombre del SP en Domain y Application.
    - El test de tabla y modelo comparten archivo.
    - Falta el test del handler.
  - Falta: `sp_helptext` (también las columnas del resumen y si existe `Id`), el request a dev, comparar con legacy y ver la pantalla a 390 px.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-SR-002-1 | Alta del submódulo `PCC_OPC` bajo Producto (`Mobile_APP_Submodulos`) y asignación a usuarios (`Mobile_APP_UsuarioSubmodulos`) | arquitecto | antes de la verificación en app de T2 |
| OPS-SR-002-2 | Correr `sp_helptext` sobre `APP_SRCerrarOP` y `APP_SRCerrarOPResumen` para confirmar: nombres exactos de parámetros (Dapper enlaza por nombre), columnas y tipos, qué fecha filtra el rango y si `Foto` es una URL completa | arquitecto | antes de cerrar T2 |

## Riesgos residuales

- **Base sin cerrar:** SR-001 sigue con verificaciones pendientes y la rama de MobileBaguer sin push. SR-002 hereda lo que no se haya verificado, incluido el `biometry: true` fijo en `auth.dart`, que el arquitecto debe revisar.
- **Conteos que pueden no coincidir:** si NHibernate junta filas con el mismo `Codigo`, legacy muestra menos OP que ConnectionAPI. Se detecta al comparar conteos en T2. Si pasa, se decide en un REQ hijo; no se oculta.
- **`Foto` puede ser relativa:** en ese caso hay que armarle una base, y eso se decide con el resultado de OPS-SR-002-2.
- **Imagen del módulo:** la de `PCC_OPC` en `module_images.dart` será provisional, como la de `PCC_COR`.
- **Sin pruebas de backend:** ConnectionAPI no tiene harness, así que el backend se verifica por request.

## Correcciones de auditoría

| Hallazgo | Cambio | Archivo(s) | Evidencia |
|---|---|---|---|
| P1 · costos «18.450.000 $» en vez de «$ 18.450.000» (CA7) | Formateador explícito `NumberFormat("'$ '#,##0", 'es_CO')` | `pcc_op_card.dart`, `test/.../pcc_op_card_test.dart` (nuevo) | MobileBaguer `8d660159`. 3 widget tests: rojo antes del arreglo, verde después y rojo de nuevo con la mutación. `flutter test` 53/53 |
| P2 · «Todas» y «No se encontraron resultados» a la vez | No se corrige: no es gate y el arquitecto no lo marcó | — | Pendiente para QA o para un fix |
| P3 | No se corrigen: deuda ya anotada en las tasks | — | — |
