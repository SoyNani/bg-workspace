# App legacy / ShowRoom «En espera» (`ENES`) — mapa de contexto

> Reconocimiento de solo lectura para SR-004. Lo no verificado en código va marcado POR CONFIRMAR. No se consultó la BD.

## Qué hace este módulo

Consulta de solo lectura del menú ShowRoom de la app legacy que lista las **referencias «en espera»** de una marca y un género, según el **tipo de espera**: «Congelado» o «Zona Franca». Por cada referencia muestra foto, stock, si hay stock en tienda (con los días de traslado), referencia, marca y nombre.

- Una sola pantalla Xamarin (`ProductoEnEsperaPage`) con un formulario de filtros y un `WebView` embebido.
- El resultado **no es nativo**: es una vista Razor (`ProductoEnEspera/Informe`) servida por ApiBaguer y cargada en el `WebView`.
- **No escribe en BD**, no tiene acciones por tarjeta, no tiene permisos de botón, no tiene offline, no tiene totales ni resumen.
- Sin filtro de fechas real: el VM envía `Fecha1`/`Fecha2` (= hoy), pero no hay selector en la pantalla y el servidor los ignora.

Código legacy de permiso: `ENES` (`Constantes.SHOWROOM_EN_ESPERA`). Destino: submódulo de Producto en MobileBaguer + ConnectionAPI (ADR-002). El código destino está POR CONFIRMAR (ver Incógnitas).

## Actores

- Usuario de la variante empresa con permiso `ENES` (lo valida `usuario/validarPermiso` al abrir).
- ApiBaguer: `ProductoEnEsperaController` (JSON de filtros y HTML del informe).
- BD (vía NHibernate): `APP_Marcas`, `APP_Genero`, `APP_SREnEspera`, `SBERP_WMSCongelados`.

## Cómo se abre

1. ShowRoom → `Pages/PagesPopup/SubMenuShowRoomPopup.xaml` l.82-90: ícono `icon_congelado.png`, texto «En espera», `MenuIrCommand` con `CommandParameter="ENES"`.
2. `ViewModel/SubMenuViewModel.cs` l.30-44: `POST usuario/validarPermiso` con `Permiso = "ENES"` (loader «Espere»). Si `Status == "success"`: `DialogUtils.LoadWaiting(true)` y `switch`.
3. l.78-81: `case Constantes.SHOWROOM_EN_ESPERA` → `NavigationPage(new ProductoEnEsperaPage())` y `PopupNavigation.Instance.PopAllAsync()`.

Es el mismo mecanismo que PCCO, PCCC y CIOP.

## Endpoints / rutas (ApiBaguer)

| Acción | Ruta | Método | Token | Entrada | Salida | SP |
|---|---|---|---|---|---|---|
| `Data` | `ProductoEnEspera/Data` | POST (`[HttpPost]`) | Header `Authorization` (`Helper.Autorizado(Request.Headers)`) | `{}` (el app manda un `ProductoEnEsperaModel` vacío) | JSON sin envoltura: `{ marcas: string[], generos: string[], tipoEspera: ["Congelado","Zona Franca"] }`. Sin token: `{ error: "Usuario no autorizado" }` con 200 | `APP_Marcas`, `APP_Genero` (sin parámetros). `tipoEspera` está **fijo en código** |
| `Informe` | `ProductoEnEspera/Informe` | GET (sin atributo de verbo) | Querystring `Token` (`Helper.Autorizado(_token)`, **sí valida**, a diferencia de `ShowRoom/InformePCC`) | Querystring `Token`, `TipoEspera`, `Genero`, `Marca`, `Fecha1`, `Fecha2` (las fechas se ignoran). Recibe un `MasVendidosForm form` que no usa | HTML (vista Razor). Sin token: JSON `{ error: "Usuario no autorizado" }` pintado en el WebView | `APP_SREnEspera` y, si es Congelado, `SBERP_WMSCongelados` |

Ruta MVC por convención `{controller}/{action}/{id}`. `Controllers/ProductoEnEsperaController.cs`: `Data` l.22-33; `Informe` l.35-58.

### SP en el orden en que se llaman (`Informe`)

**Tipo de espera «Congelado»** (comparación `tipoEspera.ToLower() == "congelado"`, l.44):
1. `EXEC SBERP_WMSCongelados` (sin parámetros) → `List<WmsReferenciaCongeladosEntity>` (`UtilRepository.ConsultarCongeladosWMS`, l.2095-2105).
2. `EXEC APP_SREnEspera :Marca, :Genero, :TipoEspera` → `List<ProductoEnEspera>` (`UtilRepository.ProductosEnEspera`, l.388-400). Los tres con `SetString`.
3. **Filtro en memoria** (l.48): se dejan solo las filas cuya `Referencia` esté en la lista de congelados del WMS (`Todos.Where(x => Congelados.Any(c => c.Referencia == x.Referencia))`). Comparación exacta de string, sensible a mayúsculas y espacios.

**Cualquier otro tipo («Zona Franca» o vacío):** solo `EXEC APP_SREnEspera :Marca, :Genero, :TipoEspera` (l.53), sin filtro adicional.

Ambos SP corren con la misma sesión NHibernate (`Persistencia/FluentySessionFactory.cs` → `AbrirSession()`), es decir, la misma cadena de conexión. Sin try/catch: un error de SP da 500 HTML en el WebView.

`Data` (sin parámetros): `EXEC APP_Marcas` (`UtilRepository.Marcas`, l.420-427) y `EXEC APP_Genero` (`UtilRepository.Generos`, l.429-436), ambos `List<string>`. Son los mismos SP que usan PCCO (`ShowRoom/FiltrosPccOp`) y Menos Vendido.

## Lógica de negocio (paso a paso)

`ViewModel/ProductoEnEsperaViewModel.cs` (hereda de `Model/ProductoEnEsperaModel.cs`):

1. Constructor (l.19-33): `VisibleBuscar = false` (lupa y WebView ocultos), `VisibleBuscarForm = true` (formulario visible); `Fecha1 = Fecha2 = DateTime.Today` (l.28-29); ejecuta `IniciarCommand`; engancha `Navigated`/`Navigating` del WebView (loader off/on, l.100-108).
2. `Inciar()` (l.42-54):
   - Lee el usuario de SQLite y arma `url = SERVER_URL + "ProductoEnEspera/Informe" + "?Token=" + usuario.Token`.
   - `POST ProductoEnEspera/Data` (`ProductoEnEsperaService.Post` → `HttpService.RequestByPost`, header `Authorization = Usuario.Token`).
   - Asigna `Marcas`, `Generos`, `TiposDeEspera` y **preselecciona solo la marca `"**TODAS**"`** (l.52). Género y tipo de espera quedan vacíos.
   - Apaga el loader que encendió `SubMenuViewModel`.
   - **Sin manejo de error**: si `RequestByPost` devuelve `null`, `model.Marcas` lanza `NullReferenceException`. Si el token es inválido, el JSON `{error}` deserializa con listas nulas y los pickers quedan vacíos sin aviso.
3. Formulario (`Pages/ProductoEnEsperaPage.xaml` l.37-52), dentro de un `Frame` gris:
   - `Label` «Marca» + `Picker` título «Seleccione Marca».
   - `Label` «Genero» + `Picker` «Seleccione Genero».
   - `Label` «Tipo Espera» + `Picker` «Seleccione tipo esepra» (sic, errata).
   - Separador gris de 1 px y botón «Consultar» (`EnviarCommand`).
   - **No hay** selectores de fecha ni botón «Cerrar» (PCCO sí los tiene).
4. «Consultar» → `Enviar()` (l.57-89). Validaciones en este orden, diálogo «Alerta»:
   - Marca vacía → «Debe seleccionar la marca» (no salta: viene `**TODAS**`).
   - Género vacío → «Debe seleccionar el genero».
   - Tipo de espera vacío → «Debe seleccionar el tipo de espera».
   - `(Fecha2 - Fecha1).Days < 0` → «La fecha inicial no debe ser menor.» (nunca salta: ambas son hoy y no se editan).
   - Pasa: `LoadWaiting(true)`; si hay red (`Helper.CheckForInternetConnection(true)`), oculta el formulario, muestra WebView y lupa, y asigna
     `webView.Source = url + "&TipoEspera=…&Genero=…&Marca=…&Fecha1=yyyy-MM-dd&Fecha2=yyyy-MM-dd"` (l.83). Valores **sin URL-encode** («Zona Franca» lleva espacio; `**TODAS**` viaja literal).
   - Sin red: el loader de l.77 queda encendido (no se apaga en ese camino). POR CONFIRMAR en dispositivo.
5. Lupa del `TitleView` (`BuscarCommand` → `Buscar()`, l.92-98): vuelve a mostrar el formulario y oculta el WebView. Los filtros conservan su selección.

Título de la barra: `icon.png` + « Producto En espera» (con espacio inicial, 18 px).

## Vista Razor `Views/ProductoEnEspera/Informe.cshtml`

Layout `Views/Shared/_Layout.cshtml` (vía `_ViewStart`): Bootstrap + `Content/style.css` (Inspinia). Sin JS, sin encabezado, sin conteo, sin estado vacío (si no hay filas, página en blanco).

Una tarjeta por fila de `ViewBag.Data`, en el orden del SP (o del filtro de congelados), en `row > col-md-3 > ibox > ibox-content` (en teléfono, una por fila a ancho completo):

| Elemento | Campo | Formato / estilo |
|---|---|---|
| Foto | `Foto` (URL) | `<img src>` **sin ancho fijo** (a diferencia de PCCO, que usa `width:100%`); sin placeholder |
| Insignia verde, esquina superior derecha sobre la foto | `Stock` (string, tal cual) | `.product-price`: 14 px, negrita, blanco sobre `#1ab394`, `top:-32px; right:0` |
| Rótulo «Stock» | — | 11 px, `position:absolute; right:5px; top:-1px` |
| Insignia azul, esquina superior izquierda (solo si `StockTienda == "Si"`, comparación exacta) | «Stock Tienda» + `DiasTraslado` + « d» | `.product-stock`: blanco sobre `#007bff`; los días en `label-inverse` (`#262626`) |
| Referencia | `Referencia` | `small text-muted`, a la izquierda |
| Marca | `Marca` | `small`, flotando a la derecha |
| Nombre | `NombreRef` | 10 px, `margin-top:20px` |

No se pinta `Id`. Sin colores condicionales, enlaces ni acciones.

## Base de datos

### Entidades (ApiBaguer)

`Entity/ProductoEnEspera.cs`, fila de `APP_SREnEspera`:

| Campo | Tipo C# | Notas |
|---|---|---|
| `Id` | int (Id NHibernate, `protected set`) | no se pinta |
| `Referencia` | string | se pinta; clave del cruce con congelados |
| `NombreRef` | string | se pinta |
| `Marca` | string | se pinta |
| `Foto` | string (URL) | se pinta |
| `Stock` | **string** | se pinta tal cual; tipo real en el SP POR CONFIRMAR |
| `StockTienda` | string | bandera; la vista compara con `"Si"` |
| `DiasTraslado` | int | se pinta solo si `StockTienda == "Si"` |

`Entity/WmsReferenciaCongeladosEntity.cs`, fila de `SBERP_WMSCongelados`: `Referencia` string, mapeada a la columna **`generico`** (`Id(x => x.Referencia).Column("generico")`).

### Mapeos (ojo: nombres de archivo cruzados)

- `Mapping/WmsReferenciaCongeladosMapping.cs` **contiene la clase `ProductoEnEsperaMapping`** (`Table("ProductoEnEspera")`, `Id(Id)` + los 7 `Map`).
- `Mapping/ProductoEnEsperaMapping.cs` **contiene la clase `WmsReferenciaCongeladosMapping`** (`Table("WmsCongelados")`).
- Las `Table(...)` son nominales: los datos salen de `CreateSQLQuery(...).AddEntity(...)`.

### Modelo del app (Xamarin)

`Model/ProductoEnEsperaModel.cs`: `Status`, `Message`, listas `Marcas` (`marcas`), `Generos` (`generos`), `TiposDeEspera` (`tipoEspera`); seleccionados `SelectedMarca`, `SelectedGenero`, `SelectedTipoDeEspera`; `Fecha1`, `Fecha2` (DateTime); visibilidad `VisibleBuscar`, `VisibleBuscarForm`. No hereda de `PccOpFiltrosModel`.

## Frontend

Xamarin nativo para filtros + WebView para el resultado (ver arriba). Una sola pantalla; sin navegación a detalle.

## Estado en Flutter / ConnectionAPI

Grep (sensible a mayúsculas) de `APP_SREnEspera`, `SBERP_WMSCongelados`, `WMSCongelados`, `EnEspera`, `en_espera`, `'ENES'`, `TipoEspera`, `Zona Franca` en `MobileBaguer/lib`, `MobileBaguer/test` y `ConnectionAPI`: **sin resultados**. No existe nada del módulo.

Lo que sí existe y sirve:

- **Filtros marca/género**: `ConnectionAPI/API/Controllers/ProductoController.cs` `GET api/producto/marcas|generos` (`[Authorize]`) con los mismos `APP_Marcas`/`APP_Genero` (`ProductoRepository.cs` l.40-100). En Flutter, `lib/data/producto/source/filtros_api_service.dart` y `FiltrosBloc` (`producto/mas_vendido/bloc/`), que trata `'TODAS'` (sin asteriscos) como «sin selección» (ver `PCCO.md` §Riesgos).
- **Pariente más cercano: Menos Vendido (`MEVEN`)**. Legacy con la misma forma (filtros Marca + Género, Razor con tarjeta de foto e insignias `product-price`, `Referencia`, `Marca`, `NombreRef`, `Stock`). Ya migrado: `GET api/producto/menos-vendidos?marca=&genero=` (`ProductoController.cs` l.255-269), Dapper `APP_SRMenosVendidos` con `@Marca`, `@Genero` (`ProductoRepository.cs` l.282-302); Flutter `lib/presentation/modules/producto/menosVendido/` (bloc `filtros`/`imagenes`/`productos`, `widget/filters/filtro_expandible.dart`, `filtro_dropdown.dart`, `cards/producto_menos_vendido_card.dart`, `modals/image_modal.dart`, shimmers). Es la mejor plantilla para backend (query MediatR + Dapper) y UI.
- **SR-002 (rama `feature/SR-002`)**: `producto/pcc_op_por_cerrar/widgets/` (`pcc_op_filtros`, `pcc_op_filtro_selector`, `pcc_op_barra_resultados`, `pcc_op_loading_shimmer`) con filtros plegables e ícono en el AppBar; patrón visual a seguir si se quiere coherencia con el menú ShowRoom migrado. Código registrado ahí: `'PCC_OPC': '/pcc-op-por-cerrar'`.
- **Precedente de SP `SBERP_*` en ConnectionAPI**: ya se llaman con la conexión por defecto en `MesaServicioRepository`, `EncuestaRepository`, `RrhhRepository`, `TratamientoDatosRepository`. «Congelado» de WMS también aparece en CEDI (`WmsMantenimientoRepository.cs` l.62, `APP_WMSMantenimientoSacarCongelado`; `TrasladoConsolidado.WMSCongelado`), sin relación directa con esta consulta.
- Registro del submódulo: `lib/core/services/modules_service.dart` (bloque `// Producto`, l.28-43), `GoRoute` en `app_router.dart`, DI en `service_locator.dart`, `ApiUrls`, imagen en `module_images.dart` (mismo patrón que SR-001).

## Dependencias

- **No comparte `ShowRoom/FiltrosPccOp`** ni `PccOpFiltrosModel`: tiene su propio endpoint `ProductoEnEspera/Data` y modelo. Comparte solo los SP `APP_Marcas` y `APP_Genero` (también usados por PCCO, CIOP y Menos Vendido).
- **No comparte vista ni entidad** con PCC Corte ni PCC Op por Cerrar. Diferencias con PCCO: sin fechas, sin prenda, con tipo de espera; sin resumen; tarjeta de producto (stock), no de OP (costos); token validado en `Informe`.
- Comparte el patrón Xamarin «formulario + WebView + lupa» con PCCO y el popup/validación de permiso del submenú ShowRoom.
- Depende de WMS (`SBERP_WMSCongelados`) solo para «Congelado».

## Casos edge conocidos

- **Doble filtro de congelados**: `APP_SREnEspera` ya recibe `TipoEspera = "Congelado"` y aun así el controlador intersecta en memoria con `SBERP_WMSCongelados`. Al migrar hay que replicar el cruce (en el handler o con un SQL que no modifique los SP, por ADR-001), o confirmar que el SP ya lo hace y el cruce sobra.
- **`TipoEspera` case-insensitive** en el controlador (`ToLower()`), pero el SP recibe el valor tal cual.
- **Identidad NHibernate**: `ProductoEnEspera` se mapea con `Id`. Si el SP repite `Id`, legacy muestra filas duplicadas de la primera instancia; con Dapper se verían las filas reales. `SBERP_WMSCongelados` con `Id = Referencia`: duplicados se colapsan, sin efecto en el `Any`.
- **`**TODAS**`**: la marca se preselecciona con el literal; el género no. Si `APP_Genero` incluye `**TODAS**`, el usuario lo elige a mano. Convención distinta a `FiltrosBloc` (`'TODAS'`).
- **Querystring sin codificar**: «Zona Franca» lleva espacio (el WebView lo suele tolerar); marcas con `&` romperían la consulta.
- `Stock` y `StockTienda` son strings; `StockTienda` se compara con `"Si"` exacto (sin tilde).
- Sin estado vacío ni mensaje de error en la vista; un fallo de `Data` cuelga la pantalla (NRE) o deja pickers vacíos.
- Sin red al consultar, el loader queda encendido (POR CONFIRMAR).
- Imagen sin ancho fijo en la vista: en teléfono puede desbordar o verse a tamaño natural (POR CONFIRMAR con el CSS de `ibox-content`).

## Incógnitas POR CONFIRMAR

1. **Código del submódulo en Flutter/BD**: ADR-002 fija `PCC_XXX` para pantallas PCC, pero «En espera» no es PCC. ¿`ENES`, `PROD_ENES`, `PCC_ENES`? ¿Alta en la BD y relación con el permiso legacy `ENES`?
2. Cuerpo de `APP_SREnEspera`: columnas y tipos reales (`Stock` ¿numérico?), cómo interpreta `**TODAS**` en marca y género, qué hace con `TipoEspera` (¿ya filtra congelados?), orden de las filas, si filtra por usuario.
3. `SBERP_WMSCongelados`: ¿devuelve solo `generico`? ¿está en la misma BD que usa ConnectionAPI por defecto? ¿volumen (el cruce en memoria es O(n·m))?
4. ¿`APP_Genero` incluye `**TODAS**`? (`APP_Marcas` parece que sí, porque el VM lo preselecciona).
5. ¿Se mantiene la lista fija `["Congelado","Zona Franca"]` en backend o se expone en un endpoint?
6. ¿Se agregan filtros de fecha? Hoy no existen en la práctica; la recomendación es no agregarlos.
7. Diseño destino: ¿tarjeta tipo Menos Vendido (`producto_menos_vendido_card`) o tipo PCC Op por Cerrar? ¿Visor de imagen (`image_modal`)?
8. Comportamiento real en dispositivo del loader sin red y de la imagen sin ancho.

## Archivos clave

**Legacy App** (`repos/legacy/App/Supervisor/`)
- `Pages/PagesPopup/SubMenuShowRoomPopup.xaml` l.82-90
- `ViewModel/SubMenuViewModel.cs` l.30-44, l.78-81
- `Pages/ProductoEnEsperaPage.xaml`, `Pages/ProductoEnEsperaPage.xaml.cs`
- `ViewModel/ProductoEnEsperaViewModel.cs`
- `Model/ProductoEnEsperaModel.cs`
- `Services/ProductoEnEsperaService.cs`
- `Helpers/Constantes.cs` l.56 (`PAGE_VALIDAR_PERMISO`), l.73 (`PAGE_PRODUCTO_EN_ESPERA_DATA`), l.84 (`PAGE_PRODUCTO_EN_ESPERA_INFORME`), l.174 (`SHOWROOM_EN_ESPERA = "ENES"`)

**Legacy ApiBaguer** (`repos/legacy/ApiBaguer/`)
- `Controllers/ProductoEnEsperaController.cs`
- `Repository/UtilRepository.cs` l.388-400, l.420-436, l.2095-2105
- `Entity/ProductoEnEspera.cs`, `Entity/WmsReferenciaCongeladosEntity.cs`
- `Mapping/WmsReferenciaCongeladosMapping.cs` y `Mapping/ProductoEnEsperaMapping.cs` (clases cruzadas)
- `Views/ProductoEnEspera/Informe.cshtml`; CSS `Content/style.css` l.1387 (`label-inverse`), l.6786 (`product-price`), l.6797 (`product-stock`)

**Flutter / ConnectionAPI (referencia)**
- `repos/flutter/ConnectionAPI/API/Controllers/ProductoController.cs` (marcas, géneros, menos-vendidos)
- `repos/flutter/ConnectionAPI/Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs`
- `repos/flutter/MobileBaguer/lib/presentation/modules/producto/menosVendido/`
- `repos/flutter/MobileBaguer/lib/core/services/modules_service.dart`
- Rama `feature/SR-002`: `lib/presentation/modules/producto/pcc_op_por_cerrar/`

> Actualizado: 2026-11-10
