# PCCO — «PCC OP por Cerrar» (mapa de contexto)

> Reconocimiento de solo lectura para SR-002. Lo no verificado va marcado POR CONFIRMAR.

## Qué es

Pantalla de consulta (solo lectura) del menú ShowRoom de la app legacy que muestra las **órdenes de producción (OP) de proyectos PCC pendientes de cierre** en un rango de fechas, filtradas por marca, género y tipo de prenda. El resultado NO se dibuja en Xamarin: es una **vista Razor** (`ShowRoom/InformePCC`) servida por la API legacy y cargada en un `WebView` embebido. La vista tiene dos bloques: **RESUMEN** (tabla Marca / Tipo Prenda / Unid. Prod. / Ref.) y **DETALLE** (una tarjeta por OP con foto, costo, presupuesto, programadas, fecha de cierre y prórroga). No escribe, no tiene acciones, no tiene offline.

Código legacy de permiso: `PCCO` (`Constantes.SHOWROOM_PCC_OP_POR_CERRAR`). Destino: submódulo del módulo Producto en Flutter `MobileBaguer` + `ConnectionAPI` (código destino POR CONFIRMAR; por analogía con SR-001 sería algo como `PCC_OPC`).

## Dónde vive

### Legacy App (`repos/legacy/App/Supervisor/`)
- `Pages/ShowRoomPccOpPorCerrarPage.xaml` (título «PCC OP por Cerrar», l.10; botón lupa en la barra l.26-40; formulario de filtros l.48-100; `WebView x:Name="MyWebView" HeightRequest="10000"` l.101).
- `Pages/ShowRoomPccOpPorCerrarPage.xaml.cs`: expone `public WebView webView = MyWebView` (l.17) y crea el VM pasándole la página (`new ShowRoomPccOpPorCerrarVM(this)`, l.21).
- `ViewModel/ShowRoomPccOpPorCerrarVM.cs` (hereda de `PccOpFiltrosModel`).
- `Model/PccOpFiltrosModel.cs`: listas `prendas` (l.11), `marcas` (l.23), `generos` (l.35), `auditado` (l.58) y propiedades seleccionadas + visibilidad.
- `Helpers/Constantes.cs`: l.91 `PAGE_SHOWROOM_PCC_OP_CIERRES = "ShowRoom/InformePCC"`; l.156 `SHOWROOM_PCC_OP_POR_CERRAR = "PCCO"`.
- Acceso: `Pages/PagesPopup/SubMenuShowRoomPopup.xaml` l.145-148 (`CommandParameter="PCCO"`, ícono `icon_PCC_OP_por_Cerrar.png`); `ViewModel/SubMenuViewModel.cs` l.112-113.
- Compartido: `ViewModel/CierresOPViewModel.cs` l.54-55 usa el mismo `ShowRoom/FiltrosPccOp` (Cierres OP).

### Legacy API (`repos/legacy/ApiBaguer/`)
- `Controllers/ShowRoomController.cs`: `FiltrosPccOp` l.106-126; `InformePCC` l.132-157.
- `Repository/ShowRoomRepository.cs`: `PPccOpPorCerrar` l.57-71 (SP `APP_SRCerrarOP`); `PPccOpPorCerrarResumen` l.79-93 (SP `APP_SRCerrarOPResumen`).
- `Repository/UtilRepository.cs`: `Marcas()` l.420-427 (`EXEC APP_Marcas`), `Generos()` l.429-436 (`EXEC APP_Genero`), `TipoPrendas()` l.1483-1490 (`EXEC APP_TipoPrenda`); todos devuelven `List<string>`.
- `Entity/PccOpPorCerrarEntity.cs` (contiene también `PccOpPorCerrarResumenEntity`, l.31-38).
- `Mapping/PccOpPorCerrarMapping.cs` (`Table("PccOpPorCerrarMapping")`, `Id(Codigo)`), `Mapping/PccOpPorCerrarResumenMapping.cs` (`Table("PccOpPorCerrarResumenMapping")`, `Id(Id)`).
- `Views/ShowRoom/InformePCC.cshtml` con layout `Views/Shared/_Layout.cshtml` (vía `_ViewStart`): Bootstrap + `Content/style.css` (clases Inspinia `ibox`, `product-desc`, `product-price`, `label-primary`, `label-warning`).

### Flutter / ConnectionAPI
No existe nada de PCCO (ver Estado).

## Flujo de usuario

1. ShowRoom → ícono «PCC OP por Cerrar» → `usuario/validarPermiso` con `PCCO` (mecanismo compartido del submenú) → abre `ShowRoomPccOpPorCerrarPage`.
2. Constructor del VM (`ShowRoomPccOpPorCerrarVM.cs` l.19-29): `Inciar()`, `ConsultarFiltros()`, comandos, y muestra el formulario (`MostrarFiltro(false, true)`: WebView y lupa ocultos, formulario visible).
3. `Inciar()` (l.31-40): **Fecha Inicial = hoy − 1 año** (l.33, asignada al campo sin notificar; funciona porque el `BindingContext` se asigna después), **Fecha Final = hoy** (l.34). Lee el usuario de SQLite y arma `url = SERVER_URL + "ShowRoom/InformePCC" + "?Token=" + usuario.Token` (l.39). Engancha `Navigating` (loader on) y `Navigated` (loader off) del WebView (l.130-138).
   - Los inicializadores de campo (hoy / hoy+30, l.142 y l.153) quedan sobrescritos por `Inciar()`.
4. `ConsultarFiltros()` (l.96-118): loader → `POST ShowRoom/FiltrosPccOp` con cuerpo `{}`; si la respuesta no es nula llena `Marcas`, `Generos`, `Prendas` y preselecciona **`"**TODAS**"`** en los tres (l.109-111). Si es nula: «Error!» / «Ha ocurrido un error intentelo nuevamente».
5. Formulario (XAML l.48-100), en este orden: `CustomPicker` «Marca», «Genero», «Prenda»; `CustomDatePicker` «Fecha Inicial» y «Fecha Final» (formato `dd/MMM/yyyy`); botón «Consultar» (MainColor); botón «Cerrar» (GrayColor, oculta el formulario y muestra el WebView).
6. «Consultar» (`ConsultarPccOpCerrar`, l.48-80), validaciones en orden:
   - `FechaDesde > FechaHasta` → «Alerta» / «La fecha inicial no debe ser menor.» (texto invertido respecto a la regla real).
   - Marca vacía → «Debe seleccionar la marca»; Género vacío → «Debe seleccionar el género»; Prenda vacía → «Debe seleccionar la marca» (**bug de texto**, l.71). En la práctica no saltan porque se preselecciona `**TODAS**`.
   - `Helper.CheckForInternetConnection(true)`; si hay red: oculta formulario, muestra WebView y la lupa, y asigna
     `webView.Source = url + "&FechaDesde=yyyy-MM-dd&FechaHasta=yyyy-MM-dd&Marca=…&Genero=…&TipoPrenda=…"` (l.78). Los valores **no se codifican** (URL-encode); «todos» viaja como el literal `**TODAS**`.
7. La lupa de la barra (`MostrarFiltroCommand`) vuelve a mostrar el formulario y oculta el WebView. No hay navegador externo; todo ocurre en el WebView embebido.

## Contratos API legacy

| Acción | Ruta | Método | Entrada | Salida | SP |
|---|---|---|---|---|---|
| `FiltrosPccOp` | `ShowRoom/FiltrosPccOp` | POST | `{}`; token en header (`Helper.Autorizado(Request.Headers)`, si falla `Helper.NoAutorizado()`) | JSON **sin envoltura**: `{ marcas: string[], generos: string[], prendas: string[], auditado: ["**TODAS**","Si","No"] }` | `APP_Marcas`, `APP_Genero`, `APP_TipoPrenda` (sin parámetros, sin filtro por usuario) |
| `InformePCC` | `ShowRoom/InformePCC` | GET (sin atributo de verbo) | Querystring `Token`, `FechaDesde`, `FechaHasta`, `Marca`, `Genero`, `TipoPrenda` | HTML (vista Razor) | `APP_SRCerrarOPResumen` y luego `APP_SRCerrarOP` |

Detalle de `InformePCC` (`ShowRoomController.cs` l.132-157):
- **No valida token ni permiso**: la validación está comentada (l.135-137). La URL es pública; el token viaja en el querystring pero se ignora.
- Valores por defecto en servidor si falta el parámetro: fechas = hoy en formato `"yyyy-M-dd"` (mes sin cero, l.139); marca/género/prenda = `"**TODAS**"` (l.140, l.146-150).
- Llama **primero** `PPccOpPorCerrarResumen` → `ViewBag.DataResumen` (l.154) y **luego** `PPccOpPorCerrar` → `ViewBag.Data` (l.155). `ViewBag.UrlPath` para los CSS del layout. No hay modelo tipado (`return View()`).
- Ambos SP: `EXEC <SP> :fechaDesde, :fechaHasta, :marca, :genero, :tipoPrenda`, todos como **string** (`ShowRoomRepository.cs` l.61-68 y l.83-90). «Todos» se pasa como el literal `**TODAS**`; el SP debe interpretarlo (POR CONFIRMAR).
- Sin try/catch: un error de SP da 500 HTML en el WebView.

## Entidades (legacy API)

`PccOpPorCerrarEntity` (`Entity/PccOpPorCerrarEntity.cs` l.8-29), fila de `APP_SRCerrarOP`:

| Campo | Tipo | ¿Se pinta en la vista? |
|---|---|---|
| `Codigo` | string (Id NHibernate) | no |
| `NombreRef` | string | sí |
| `Marca` | string | sí |
| `UndsCerradas` | int | no |
| `Foto` | string (URL) | sí (`<img src>`) |
| `FechaCierre` | DateTime | sí, vía `FechaCierreFormat` = `dd/MM/yyyy` |
| `DiasAtraso` | int | no |
| `Programadas` | int | sí |
| `CostoCierre` | double | sí, vía `CostoCierreFormat` = `ToString("#,###;(0);0.0")` |
| `Proyecto` | int | no |
| `CostoPressupuesto` | double (sic, doble «s») | sí, vía `CostoPressupuestoFormat` (mismo formato) |
| `Prorroga` | string | sí |

`PccOpPorCerrarResumenEntity` (l.31-38), fila de `APP_SRCerrarOPResumen`: `Id` string (Id NHibernate), `Marca` string, `TipoPrenda` string, `UndsProducir` string, `Ref` string.

Filtro (app): `PccOpFiltrosModel` con `List<string>` `Marcas`, `Generos`, `Prendas`, `Auditado` y seleccionados `string`.

## Vista Razor `InformePCC.cshtml` (detallada)

Sin JS propio (no define `ViewBag.JS`), sin enlaces ni acciones, sin semáforos ni colores condicionales, sin totales ni subtotales calculados en la vista. Todo agregado viene del SP de resumen.

**Estilos locales** (l.1-9): `.informe-pcc-bg-gray { background: rgba(0,0,0,.05) }`; `.label-resumen div label { font-size: 9px }`.

**Bloque 1 — RESUMEN** (l.13-53)
- Título centrado en negrita «RESUMEN» (l.13).
- Contenedor de **alto fijo 300 px** con scroll vertical (l.14).
- Encabezado (fila Bootstrap, negrita, 9 px), columnas y ancho de grilla:

| Encabezado literal | Campo origen | Col |
|---|---|---|
| «Marca» | `Marca` | col-2 |
| «Tipo Prenda» | `TipoPrenda` | col-5 |
| «Unid. Prod.» | `UndsProducir` (string, tal cual) | col-3 |
| «Ref.» | `Ref` (string, tal cual) | col-1 |

- Filas: una por registro de `ViewBag.DataResumen`, en el orden del SP, **cebra**: índice par (0, 2, …) con fondo gris `rgba(0,0,0,.05)` (l.30-34, 51). Sin formato numérico (son strings). Sin fila de total.
- Interpretación probable: una fila por Marca × Tipo de prenda con unidades a producir y número de referencias. POR CONFIRMAR con el SP.

**Bloque 2 — DETALLE** (l.55-113)
- Título «DETALLE» (l.55). Una tarjeta por registro de `ViewBag.Data` (orden del SP), cada una en `row > col-md-3 > ibox > ibox-content` (en teléfono: una tarjeta por fila, ancho completo).
- Foto a ancho completo (`<img src="@x.Foto" style="width:100%">`, l.75), sin placeholder si falta.
- Superpuestas sobre la foto, alineadas a la derecha (l.66-74):
  - Etiqueta `label-primary` (verde Inspinia): «$» + `CostoCierreFormat` + salto + «Costo OP».
  - Etiqueta `label-warning` (naranja Inspinia): «$» + `CostoPressupuestoFormat` + salto + «Presu OP».
- Debajo (l.79-105), tres insignias `label-primary` en línea: `Programadas` | `FechaCierreFormat` (`dd/MM/yyyy`) | `Prorroga`, con subtítulos de 11 px «Program», «Fecha Cierre», «Prorroga».
- `Marca` en texto pequeño gris (`text-muted`), y `NombreRef` a 10 px.
- Formato monetario `#,###;(0);0.0`: positivos con separador de miles según la cultura del servidor (POR CONFIRMAR `es-CO` → `.`); negativos entre paréntesis sin separador (p. ej. `(1234)`); cero → `0.0`; siempre con «$» delante (también para negativos: «$(1234)»). Sin decimales.
- No muestra `Codigo`, `Proyecto`, `UndsCerradas` ni `DiasAtraso` aunque el SP los trae.

## Estado en Flutter / ConnectionAPI

### Precedente Cierres OP (legacy `CierresOp/Informe`, también Razor)
- En Flutter se **dibujó nativo**, sin WebView: `lib/presentation/modules/pcc/cierresOP/` (`pages/cierre_op_page.dart` 1133 líneas, `widgets/cierre_op_card.dart` 1007, `widgets/cierre_op_shimmer.dart`, `bloc/`), datos en `lib/data/cierre_op/`, dominio en `lib/domain/cierre_op/`. Endpoint `GET /api/produccion/cierres-op` (`ConnectionAPI/API/Controllers/Produccion/CierresOPController.cs` l.31-53, SP `APP_SRCierresOP` en `Infrastructure/Persistence/Repositories/Produccion/CierreOrdenProduccionRepository.cs` l.39).
- Filtros: `MultiBlocProvider` con `sl<FiltrosBloc>()..add(CargarTodosFiltrosEvent())` (`cierre_op_page.dart` l.22-27), el `FiltrosBloc` de `producto/mas_vendido/bloc/`. Opciones desde `lib/data/producto/source/filtros_api_service.dart` (`GET producto/marcas`, `producto/generos`, `producto/tipos-prenda`, `producto/tiendas` en paralelo, l.143-165). Fechas por defecto hoy−30 → hoy (l.59-60); `showDatePicker` con `lastDate: now`; selección de marca/género/prenda en un bottom sheet con búsqueda (`_SearchableBottomSheet`, l.869) y selectores privados (`_buildFiltroSelector`, `_buildFechaSelector`, no reutilizables). Validación: «Por favor completa todos los filtros»; fechas `yyyy-MM-dd`. Muestra «N cierres encontrados» (conteo en cliente); **no tiene resumen** ni totales.
- La tarjeta `CierreOpCard` comparte casi todos los campos de `PccOpPorCerrarEntity` (codigo, nombreRef, marca, undsCerradas, foto, fechaCierre, diasAtraso, programadas, costoCierre, proyecto, costoPressupuesto) y usa `CachedNetworkImage`, `NumberFormat.currency(locale:'es_CO', symbol:'$', decimalDigits:0)` (l.384) y `DateFormat('dd/MM/yy')`; pero trae acciones (Auditar, Notitarea) y margen que PCCO no tiene. Sirve de referencia visual, no para reusar tal cual.

### Widgets reutilizables para SR-002
- `lib/presentation/modules/producto/mas_vendido/widgets/fecha_selector.dart` (`FechaSelector`; en `feature/SR-001` ganó `lastDate` opcional).
- `lib/presentation/modules/producto/mas_vendido/widgets/filtro_dropdown.dart` (`FiltroDropdown(label, value, items, onChanged)`); variante en `producto/menosVendido/widget/filters/filtro_dropdown.dart`.
- `FiltrosBloc` (`producto/mas_vendido/bloc/filtros_bloc.dart`): trata `'TODAS'` (sin asteriscos) como «sin selección» (l.139, 155, 171).
- De SR-001 (rama `feature/SR-001`): `producto/pcc_corte/widgets/` (`pcc_corte_empty_view`, `pcc_corte_error_view`, `pcc_corte_loading_shimmer`, `pcc_corte_filtro_cerrados` con dos `FechaSelector`).

### WebView en MobileBaguer
`pubspec.yaml` l.33-35: `webview_flutter ^4.0.0`, `webview_flutter_android`, `webview_flutter_wkwebview`; también `url_launcher` (l.70). Usos actuales: `customer_retention/widgets/modal_revision_template.dart` (HTML de correo) y `shared/validacion_gestos/pages/validacion_gestos_page.dart`. **Ningún informe** se muestra hoy por WebView.

### ConnectionAPI
- Filtros reutilizables: `API/Controllers/ProductoController.cs` l.120-154, `GET api/producto/marcas|generos|tipos-prenda` (`[Authorize]`), repositorio `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs` l.40-100 con **los mismos SP del legacy** `APP_Marcas`, `APP_Genero`, `APP_TipoPrenda`. Duplicados en `API/Controllers/Produccion/ProduccionController.cs` l.67-98 (repos `MarcaRepository`, `GeneroRepository`, `TipoPrendaRepository`).
- No hay nada de `APP_SRCerrarOP`/`APP_SRCerrarOPResumen`/PCCO.

### Lo que SR-001 deja hecho (rama `feature/SR-001`)
- ConnectionAPI: commits `715ad78` (abiertos) y `bf5c25c` (cerrados) — `ProductoController` + `Features/Producto/PccCorte{Abiertos,Cerrados}` + `PccCorteEntity/DTO` + `IProductoRepository/ProductoRepository`. Ya están en `origin/dev` (el diff `origin/dev...HEAD` sale vacío).
- MobileBaguer: `97ae5ea2` (T1), `4c5a7d87` (T2), `6fd67051` (ajustes de card/tabs/imagen): 26 archivos, +1836. Submódulo `producto/pcc_corte` (BLoC, página con pestañas, card, vistas vacío/error/shimmer, filtro de cerrados), `'PCC_COR': '/pcc-corte'` en `modules_service.dart`, `GoRoute` en `app_router.dart`, DI en `service_locator.dart` (+28), `ApiUrls.pccCorteAbiertos/Cerrados`, imagen en `module_images.dart`, `FechaSelector.lastDate`, prueba `test/.../pcc_corte_bloc_test.dart`.
- **Ojo**: el rango toca `lib/data/auth/repositories/auth.dart` cambiando `biometry: isBiometryEnabled` por `biometry: true` (ajuste de depuración que no debería viajar).

## Riesgos

- **Cuerpos de `APP_SRCerrarOP` y `APP_SRCerrarOPResumen` no están en los repos**: tipos reales, orden, semántica de «por cerrar», cómo se interpreta `**TODAS**` y qué fecha filtra el rango (¿fecha de cierre programada?). POR CONFIRMAR con BD.
- **NHibernate e identidad**: ambos SP se mapean con `Id` (`Codigo` y `Id`). Si un SP devuelve filas con Id repetido, NHibernate entrega la misma instancia repetida y el legacy mostraría filas duplicadas en vez de distintas. Con Dapper en ConnectionAPI se verían las filas reales: posible diferencia visible. POR CONFIRMAR.
- **«Todos» con dos convenciones**: legacy `**TODAS**` (lo espera el SP); `FiltrosBloc` de Flutter usa `'TODAS'`. Si `APP_Marcas` ya incluye `**TODAS**` en la lista (el legacy lo preselecciona como ítem del Picker, lo que sugiere que sí), hay que respetarlo o normalizar en backend. POR CONFIRMAR.
- **Seguridad**: `InformePCC` es pública (token comentado) y el token viaja en querystring. En ConnectionAPI debe ir con `[Authorize]` y, de ser exigido, `IValidadorPermisos`.
- **Querystring sin codificar** en el legacy: marcas con espacios o `&` pueden romper el filtro hoy; en Flutter usar `queryParameters` de Dio.
- **Formato monetario** `#,###;(0);0.0` con «$» delante y paréntesis en negativos: decidir si se replica o se usa `NumberFormat.currency(es_CO)` como en Cierres OP.
- **Resumen como strings** (`UndsProducir`, `Ref`): tipos reales POR CONFIRMAR; no hay total general.
- **Rango por defecto** hoy−1 año → hoy (no hoy−30 como Cierres OP). Mensajes de validación del legacy con errores de texto; no replicar literalmente.
- **Fotos**: `Foto` se usa como URL absoluta tal cual; dominio/contenedor y si requiere prefijo POR CONFIRMAR (SR-001 tuvo que ajustar URLs de imagen en `6fd67051`).
- **Rama SR-001** incluye `biometry: true` en `auth.dart`; si SR-002 se basa en ella, arrastra ese cambio.

## Incógnitas (para el arquitecto)

1. ¿Dibujo nativo (precedente Cierres OP) o WebView a la Razor legacy? El precedente y la seguridad apuntan a nativo + endpoint nuevo en `ProductoController`.
2. ¿Un endpoint que devuelva `{ resumen: [], detalle: [] }` o dos endpoints? (el legacy llama los dos SP en la misma petición).
3. Código de submódulo/permiso destino y alta en BD (análogo a `PCC_COR`). POR CONFIRMAR.
4. Convención de «todos» (`**TODAS**` vs `TODAS` vs omitir parámetro) y si `APP_Marcas`/`APP_Genero`/`APP_TipoPrenda` ya la incluyen.
5. ¿Mostrar campos que el legacy trae pero no pinta (`Codigo`, `Proyecto`, `UndsCerradas`, `DiasAtraso`)?
6. ¿`lastDate` del selector: hoy o permitir futuro? (el legacy no limita, y «por cerrar» puede mirar fechas futuras). POR CONFIRMAR con el SP.
7. ¿Validar permiso en backend (`IValidadorPermisos`)?
8. ¿Base de la rama: `dev` (si SR-001 ya está fusionado en MobileBaguer) o `feature/SR-001`? Revertir `biometry: true` antes.
