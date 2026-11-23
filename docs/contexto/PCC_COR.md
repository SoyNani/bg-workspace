# PCC_COR — «PCC Corte» (mapa de contexto)

> Reconocimiento de solo lectura. Lo no verificado va marcado POR CONFIRMAR.

## Qué es

Pantalla de consulta (solo lectura) del menú ShowRoom de la app legacy que lista los **proyectos de producción (PCC) que están en la etapa de corte**: los abiertos (actuales) y los cerrados en un rango de fechas. No captura datos, no escribe, no escanea, no toma fotos, no imprime y no tiene modo offline ni tablas SQLite.

Código legacy de permiso: `PCCC` (`Constantes.SHOWROOM_PCC_CORTE`). Código destino en Flutter/BD: `PCC_COR` (según el encargo; no existe todavía).

Nota de nombres: en el legacy hay otros elementos con «PCC» y «Corte» que NO son este módulo (ver Riesgos): `PCCO` «PCC Op por Cerrar», `InsumosCortePage` (picking de insumos de corte a taller) y todo el bloque Tracking/Estadísticas PCC de `ProduccionRepository`.

## Dónde vive

### Legacy App (`repos/legacy/App/Supervisor/`)
- `Pages/ShowRoomPCCCorte.xaml` y `.xaml.cs` (única pantalla; el code-behind solo asigna `BindingContext = new ShowRoomPCCCorteVM()`).
- `ViewModel/ShowRoomPCCCorteVM.cs`
- `Model/SRPCCCorteModel.cs`
- Acceso: `Pages/PagesPopup/SubMenuShowRoomPopup.xaml` (ícono `icon_PCCCorte.png`, texto «PCC Corte», `CommandParameter="PCCC"`), `ViewModel/SubMenuViewModel.cs` (`case Constantes.SHOWROOM_PCC_CORTE` → `new ShowRoomPCCCorte()`), `Helpers/Constantes.cs` línea 155.
- Servicio HTTP: `PeticionServiceGeneric.Post<HttpRespuestaModel<List<SRPCCCorteModel>>>(payload, ruta)` (genérico, sin servicio propio).

### Legacy API (`repos/legacy/ApiBaguer/`)
- `Controllers/ShowRoomController.cs` (acciones `PCCCorte` y `PCCCorteCerrados`, líneas ~57-100). `Controllers/ShowRoomControllerPCC.cs` es una clase vacía.
- `Repository/ShowRoomRepository.cs` (`PCCCorte()`, `PCCCorteCerrado(Fechas)`).
- `Entity/SRPCCCorteEntity.cs`, `Mapping/SRPCCCorteMapping.cs` (FluentNHibernate, `Table("APP_SRPCCCorte")`, `Id = NumeroProyecto`).
- `Form/Fechas.cs` (clase compartida; solo se usan `FechaInicio` y `FechaFin`, ambos `string`).

### Flutter / ConnectionAPI
No existe nada del módulo (ver sección Estado).

## Flujo de usuario

Una sola pantalla: «Producciones en Corte» (`ShowRoomPCCCorte`).

1. El usuario abre ShowRoom y toca el ícono «PCC Corte». La app llama `POST usuario/validarPermiso` con el código `PCCC`; si `Status != success` muestra alerta con `data.Message` y el permiso; si hay éxito navega a la pantalla.
2. Al abrirse, el constructor del VM apaga el loader y ejecuta **automáticamente** la consulta de abiertos (`ConsultarCortesAbiertos`): loader → `POST ShowRoom/PCCCorte` sin cuerpo.
3. Si `status == "success"`, llena la lista `Cortes`. Si `Data` trae filas, toma `Data[0].Cantidad` como total y arma el título de la lista: «Proyectos Abiertos en Corte (N)». Si `status != success` muestra diálogo «Error!!» con `Mensage`. Si la respuesta es nula muestra «Ocurrio un problema, intente nuevamente.».
4. Cabecera de filtros: dos selectores de fecha, «Fecha Inicial» (por defecto hoy) y «Fecha Final» (por defecto hoy + 30 días), formato `dd/MMM/yyyy`.
5. Botón «Proyectos Abiertos en Corte»: repite el paso 2-3. Las fechas NO se envían ni afectan a los abiertos.
6. Botón «Proyectos Cerrados en Corte»: valida `FechaDesde.Date > FechaHasta.Date` → alerta «La fecha desde no puede ser mayor a la fecha hasta.» y no consulta. Si es válido, `POST ShowRoom/PCCCorteCerrados` con `{FechaInicio:"yyyy-MM-dd", FechaFin:"yyyy-MM-dd"}`; mismo manejo de respuesta; título «Proyectos Cerrados en Corte (N)».
7. Cada ítem de la lista es una tarjeta de solo lectura: Descripción (título), Número Proyecto, Referencia, Unidades a cortar, Días en corte, Marca, Género, Tipo Prenda. No hay tap en la tarjeta (el `TapGestureRecognizer` está comentado).

Observaciones del código: la propiedad `CortesCerrados` existe pero no se usa (abiertos y cerrados comparten `Cortes`). Si `response.Data` fuera nulo con `success`, `new ObservableCollection(null)` lanzaría excepción (caso borde). Solo `success` se trata como éxito; cualquier otro estado muestra `Mensage`.

## Contrato API legacy

Autenticación: token vía `Helper.Autorizado(Request.Headers)`; sin token válido responde `Helper.NoAutorizado()`. Respuesta envuelta: `{ status: "success", data: [...] }`. Ambas acciones son `[HttpPost]`.

| Acción | Ruta | Método | Payload | Respuesta | SP |
|---|---|---|---|---|---|
| `PCCCorte` | `ShowRoom/PCCCorte` | POST | ninguno | `{status, data: SRPCCCorteEntity[]}` | `APP_SRPCCCorte` (sin parámetros) |
| `PCCCorteCerrados` | `ShowRoom/PCCCorteCerrados` | POST | `{FechaInicio: "yyyy-MM-dd", FechaFin: "yyyy-MM-dd"}` (`Fechas`) | `{status, data: SRPCCCorteEntity[]}` | `APP_SRPCCCorteCerrado :fechaInicio, :fechaFin` |
| (permiso) | `usuario/validarPermiso` | POST | código `PCCC` | `MenuModel {Status, Message}` | fuera de alcance (compartido) |

Campos de cada fila (`SRPCCCorteEntity`): `NumeroProyecto` (string), `Referencia` (string), `Descripcion` (string), `UnidadesCortar` (string), `DiasEncorte` (string), `Marca` (string), `Genero` (string), `TipoPrenda` (string), `Cantidad` (int; total de proyectos, leído de la primera fila).

Llamadas a otras API: ninguna. Las acciones no tienen try/catch (una excepción da 500).

## Datos

| Objeto | Tipo | Uso | Verificado |
|---|---|---|---|
| `APP_SRPCCCorte` | SP (el mapping lo declara también como `Table`) | abiertos | solo el nombre; el cuerpo no está en el repo |
| `APP_SRPCCCorteCerrado` | SP, params `fechaInicio`, `fechaFin` | cerrados | idem |

Tablas subyacentes de los SPs: POR CONFIRMAR (no hay scripts SQL en los repos). Tablas SQLite locales: ninguna.

## Reglas de negocio y validaciones

- Único control en cliente: fecha desde no puede ser mayor que fecha hasta (solo para cerrados).
- Rango por defecto: hoy → hoy+30 días (mira al futuro aunque sean «cerrados»; replicar tal cual).
- Qué es abierto/cerrado en corte y el cálculo de `DiasEncorte`, `UnidadesCortar` y `Cantidad` viven en los SPs (POR CONFIRMAR).
- `Cantidad` se toma de la fila 0; el cliente no cuenta filas.
- Permiso validado por `usuario/validarPermiso` con `PCCC` antes de navegar; las dos acciones de la API solo validan el token, no el permiso.
- Sin estados editables, sin escritura, sin offline.

## Estado en Flutter / ConnectionAPI

### MobileBaguer
- No hay nada de PCC Corte (sin resultados para `SRPCC`, `PCCCorte`, `PCC_COR`, `ShowRoom/PCC` en `lib/`).
- Módulo «Producto»: `lib/presentation/modules/producto/<submodulo>/{bloc,pages,widgets}`, `lib/domain/producto/{entities,interfaces,usecases,...}`, `lib/data/producto/{models,repositories,source,datasources}`. Existe además un módulo «PCC» separado (`presentation/modules/pcc/{cierresOP,tracking,rutero_produccion,ejecucion_dia}`) y `estadisticas/pcc/ventas_coleccion`.
- Registro de un submódulo, 4 puntos: (1) `lib/core/services/modules_service.dart`, mapa `_submoduloRoutes` bajo `// Producto` (p. ej. `'VTA_CC': '/ventas-coleccion'`, `'CORTESIA': '/cortesias'`); el código llega del backend en `modulo.submodulosList[].codigo` y el id del ítem es `${modulo.codigo}_${submodulo.codigo}`; (2) `lib/presentation/core/router/app_router.dart`, `GoRoute(path, name, builder)` con `BlocProvider(create: sl<...>)`; (3) `lib/core/di/service_locator.dart` (ApiService, repositorio, usecases, Bloc); (4) opcional `lib/core/config/images/module_images.dart` (imagen por código) y `_submoduloTags`. Rutas de API en `lib/core/constants/api_urls.dart`.
- Plantillas cercanas: `producto/cortesias` (BLoC + API service) y `estadisticas/pcc/ventas_coleccion` (equivalente del legacy `SHVC`).
- El alta de `PCC_COR` como submódulo/permiso en BD (qué tabla/SP) es POR CONFIRMAR.

### ConnectionAPI
- No hay nada de PCC Corte (sin `SRPCC`/`PCCCorte`/`PCC_COR` en `.cs`).
- Módulo Producto: `API/Controllers/ProductoController.cs` (`[Route("api/[controller]")]`, `[Authorize]`, `IMediator`, `ICurrentUserService`), `Application/Features/Producto/<Caso>/` (Query+Handler, Validator), `Domain/Interfaces/Producto/IProductoRepository.cs`, `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs` (Dapper, `CommandType.StoredProcedure`). PCC de estadísticas: `API/Controllers/Estadisticas/PccController.cs` (`api/estadisticas/pcc/ventas-coleccion`, SP `BERP_PRODUCTO_Colecciones_Ventas_Ver`). Permiso en backend: `IValidadorPermisos` / `PermisoDenegadoException` (403).
- Skill `dotnet-sp-endpoint`: está en `repos/flutter/ConnectionAPI/.agents/skills/dotnet-sp-endpoint/SKILL.md` (no en `.claude/skills`). Resumen:
  1. Entrada: nombre del SP, parámetros, columnas de retorno, controller, verbo (GET si consulta, POST si acción).
  2. Explorar un endpoint similar del mismo módulo; presentar el plan de archivos y esperar confirmación antes de generar.
  3. Domain: `Entities/<Modulo>/<X>Entity.cs` (auto-props, mapeo SQL a C#) e `Interfaces/<Modulo>/I<X>Repository.cs` (un método async).
  4. Application: `DTOs/<Modulo>/<X>DTO.cs` (Item + Response con `Items` y `Mensaje`) y `Features/<Modulo>/<X>/Get<X>/` con Query, Handler, Validator.
  5. Infrastructure: repositorio Dapper + registro en `Infrastructure/DependencyInjection.cs`; API: acción en el controller del módulo. 8-9 archivos en total.

## Riesgos e incógnitas

- **Cuerpo de `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado` no está en los repos**: hace falta el script o acceso a BD para tipos reales, tablas y semántica de abiertos/cerrados. POR CONFIRMAR.
- **BD compartida**: según el `AGENTS.md` de ConnectionAPI, ambas APIs apuntan a la misma BD de pruebas; que los SPs existan igual en producción es POR CONFIRMAR. Reusar los SPs tal cual evita lógica nueva en backend.
- **Ambigüedad de «PCC Corte»**: podría incluir además `InsumosCortePage` / `APP_CEDIPickingPCC_Taller*` / `APP_PCCCorteExternoProveedor` (picking de insumos de corte a taller con aprobación), flujo distinto y de escritura que en el legacy cuelga de `SipoTabbedPage`, no del ícono «PCC Corte». Este mapa lo trata como fuera de alcance. POR CONFIRMAR con el solicitante.
- **Ubicación**: en el legacy vive en el menú ShowRoom; en el destino irá en «Producto» con código `PCC_COR`. Falta alta de submódulo y permisos en BD y su asignación a perfiles; si `PCCC` debe mapearse a `PCC_COR`: POR CONFIRMAR.
- **Lógica en cliente a replicar**: validación de fechas, rango por defecto (hoy / hoy+30), título con `Cantidad` de la fila 0. Ningún cálculo de negocio en el cliente.
- **Seguridad**: en el legacy el permiso solo se chequea en el cliente; en ConnectionAPI conviene validarlo en el handler (`IValidadorPermisos`). POR CONFIRMAR si se exige.
- **Tipos**: `UnidadesCortar` y `DiasEncorte` llegan como string en el legacy; el tipo real del SP es POR CONFIRMAR.
- **Pruebas**: ConnectionAPI no tiene proyecto de pruebas; `test/` de Flutter no se revisó en detalle.
- **Dependencias**: la pantalla no navega a otras; comparte con otros módulos solo la clase `Fechas`, el helper de autorización y `usuario/validarPermiso`.

## Alcance ampliado

El resto de flujos PCC/Corte del legacy (PCC Op por Cerrar, Cierres OP, Tracking, Rutero, Estadísticas, Inventario, Insumos Corte, SIPO) está en `PCC.md`. Este archivo cubre solo «Producciones en Corte» (`PCCC`).
