# CIOP — «Cierres OP» (mapa de contexto)

> Reconocimiento de solo lectura para SR-003 (rediseño de Cierres OP en MobileBaguer). Flutter y ConnectionAPI leídos sobre `origin/dev` (MobileBaguer `f6cfa120`, ConnectionAPI `d677c2ca`), no sobre el checkout local. Lo no verificado va marcado POR CONFIRMAR. Sin credenciales.

## Qué hace este módulo

Consulta de las **órdenes de producción cerradas** en un rango de fechas, filtradas por marca, género, tipo de prenda y estado de auditoría. Cada OP se pinta como tarjeta (foto, costos, precio, margen, unidades, fecha de cierre) con dos acciones: **Auditado** (marca la OP como revisada, SP `APP_SRCierresOPRevision`) y **NotiTarea** (crea una tarea Taskmania «Auditoría Cierre OP #n» al usuario del parámetro `UsuarioAsignaTareaCierreOP`, vence en 3 días).

- Legacy: menú ShowRoom, código de acceso `CIOP` (`App/Supervisor/Helpers/Constantes.cs:149`, `ViewModel/SubMenuViewModel.cs:82`). Resultado en **Razor** (`CierresOp/Informe`) dentro de un `WebView`.
- Flutter: submódulo `OP_CRR` del módulo PCC, ruta `/cierres-op` (`lib/core/services/modules_service.dart:84`, `lib/presentation/core/router/app_router.dart:1258-1259`). Nativo, BLoC.

## Actores

- Usuario con acceso al submódulo (legacy `CIOP`; Flutter `OP_CRR`).
- Usuario con permiso **COP1**: ve el filtro Auditado (App) y el botón Auditado (Razor).
- Usuario con permiso **COP2**: ve el botón NotiTarea (Razor).
- Destinatario de la tarea: el usuario del parámetro de sistema `UsuarioAsignaTareaCierreOP` (legacy, si viene vacío, `DIRPRODUC1`).

## Endpoints / rutas (lado a lado)

| Paso | Legacy (App + ApiBaguer) | Flutter (MobileBaguer + ConnectionAPI) |
|---|---|---|
| Filtros | `POST ShowRoom/FiltrosPccOp` → `{marcas, generos, prendas, auditado:["**TODAS**","Si","No"]}` (`ApiBaguer/Controllers/ShowRoomController.cs:106-125`; SP `APP_Marcas`, `APP_Genero`, `APP_TipoPrenda`) | `FiltrosBloc` + `CargarTodosFiltrosEvent` (`cierre_op_page.dart:27`) → `GET api/producto/marcas|generos|tipos-prenda` (`lib/data/producto/source/filtros_api_service.dart:15-20`; mismos SP). Auditado: lista fija `['TODAS','Si','No']` en cliente (`cierre_op_page.dart:374`) |
| Consulta | WebView a `CierresOp/Informe?Token&Fecha1&Fecha2&Marca&Genero&TipoPrenda&Auditado` (`App/.../ViewModel/CierresOPViewModel.cs:45,89-90`; `ApiBaguer/Controllers/CierresOpController.cs:20-50`) | `GET api/produccion/cierres-op?desde&hasta&marca&genero&tipoPrenda[&auditado]` (`lib/data/cierre_op/datasources/cierre_op_api_service.dart:23-56`; `ConnectionAPI/API/Controllers/Produccion/CierresOPController.cs:31-53`) |
| Auditado | `POST /CierresOp/AuditadoCierreOp {Id, Usuario}` (form-urlencoded; `Usuario` sale de un `<input hidden>` de la vista) → `{status, data:<filas afectadas>}` (`CierresOpController.cs:57-69`; `informe.js:15-20`) | `POST api/produccion/marcar-auditado {numeroOP}`; usuario del JWT → `{mensaje, numeroOP, auditado:true}` (`cierre_op_acciones_api_service.dart:11-17`; `CierresOPController.cs:59-68`; `MarcarAuditadoCierreOPHandler.cs:24-52`) |
| Parámetro destinatario | `POST /servicioalcliente/consultarParametro {NombreParametro}` → string plano (`ServicioAlClienteController.cs:411-423`) | Cliente: `GET /Utils/parametro/UsuarioAsignaTareaCierreOP` (path param) y usa `response.data.toString()` (`cierre_op_acciones_api_service.dart:20-24`). API real: `GET api/Utils/parametro?nombreParametro=` → `{parametro, valor}` (`UtilsController.cs:27,52-66`). **No casan** (ver Brechas) |
| Crear tarea | `POST /tasmania/crearTareas` (form-urlencoded; `informe.js:42-80`; `TasmaniaController.cs:441-443`) | `POST Taskmania/crearTarea` JSON (`lib/core/constants/api_urls.dart:15`; `taskmania_api_service.dart:93-96`; `ConnectionAPI/API/Controllers/TaskmaniaController.cs:99-122`) |
| Permisos | App: `POST usuario/validarPermiso {Permiso:"COP1"}` (`App/.../Helpers/Constantes.cs:56,317`; `CierresOPViewModel.cs:97-104`). Razor: `ViewBag.Auditado/Notitarea` con `AccesoModuloRepository.PermisoModuloPorUsuario` (`CierresOpController.cs:40-41`) | Ninguno: `_tienePermisoFiltroAuditado = true` (`cierre_op_page.dart:53`), `_tienePermisoAuditar/_tienePermisoNotitarea = true` (`cierre_op_card.dart:29-30`) |

## Lógica de negocio (paso a paso)

### Legacy
1. `CierresOPViewModel` (ctor l.23-30): `Fecha1 = Fecha2 = DateTime.Today`; llama `ConsultarAuditado()` (COP1 → `VisibleAuditado`).
2. Carga filtros (l.55-67) y preselecciona `**TODAS**` en marca, género, prenda y auditado.
3. `Enviar()` (l.76-95): si `(Fecha2 - Fecha1).Days < 0` → «La fecha inicial no debe ser menor.»; si no, arma la URL; `**TODAS**` en auditado viaja como `Si,No`. Valores sin URL-encode.
4. `CierresOpController.Informe` (l.20-50): valida token de query; si falta un parámetro usa hoy (`yyyy-M-dd`), `**TODAS**` o `Si,No`; ViewBag con COP1/COP2; `UtilRepository.CierresOp(...)` → `EXEC APP_SRCierresOP :desde,:hasta,:Marca,:Genero,:TipoPrenda,:Auditado` (`UtilRepository.cs:222-237`).
5. Botón Auditado (`informe.js:15-20`): llama `AuditadoCierreOp` y muestra toast «Auditado» con `data.data`. **No cambia la clase del botón ni recarga**; el estado visual (outline si `Auditado=="No"`, relleno si no) solo cambia al volver a consultar (`Informe.cshtml:100-107`). No hay confirmación previa. Si el SP alterna o solo marca: POR CONFIRMAR (cuerpo del SP no está en los repos).
6. NotiTarea (`informe.js:21-80`): modal con textarea (máx. 500), valida no vacío, confirma «Desea Asignar Tarea?», lee el parámetro, arma `Usuarios:[{Id:4113, Usuario:<param>||"DIRPRODUC1", NombreUsuario:"DIEGO OSSA (DIRPRODUC1)", ...}]`, `Titulo "Auditoria Cierre OP # {id}"`, `Fecha = hoy UTC-5 + 3 días` (l.1), `ProyectoSelected:null`. El servidor usa solo `Usuario` de cada ítem; `Id` se ignora (`TasmaniaController.cs` `AgregarTarea`, l.~701-705). 4113 es el Id del usuario DIRPRODUC1 copiado del selector de Taskmania (inferido del `NombreUsuario` fijo; valor en BD POR CONFIRMAR).

### Flutter
1. `initState` (`cierre_op_page.dart:56-61`): `hasta = hoy`, `desde = hoy − 30 días`. Marca/género/prenda arrancan en `null`; auditado en `'TODAS'` (l.45-48).
2. Fechas: `showDatePicker(firstDate: 2020, lastDate: DateTime.now())` para ambos (l.767-771). No usa el `FechaSelector` compartido (`producto/mas_vendido/widgets/fecha_selector.dart`, que en dev solo tiene `lastDate`; `firstDate` llega en SR-002). **No valida desde ≤ hasta**.
3. `_consultar()` (l.826-865): exige los cinco filtros («Por favor completa todos los filtros»); fechas `yyyy-MM-dd`; auditado `'TODAS'` → no se manda; `Si`/`No` tal cual. API: auditado nulo o `Todas` → `Si,No` (`CierresOPController.cs:40-42`). Marca/género/prenda se pasan crudos al SP (sin traducción a `**TODAS**`).
4. Card (`cierre_op_card.dart`): Auditar → diálogo de confirmación (l.599-646) → `marcarAuditado` → `_esAuditado = true`, botón deshabilitado con texto «Auditado», snackbar (l.649-681, 921-923). Solo marca; no hay desmarcar. `onAuditadoChanged` no se pasa desde la página (`cierre_op_page.dart:625`): no reconsulta.
5. NotiTarea (l.684-900): diálogo con detalle obligatorio, sin confirmación extra; lee parámetro; `CrearTareaRequestModel(titulo "Auditoría Cierre OP #n", detalle, fechaTarea = fecha = ahora + 3 días 'yyyy-MM-ddTHH:mm:ss', usuarios:[{id:0, usuario:<param>, nit:'', esInformativa:false}], requiereFoto:false)`. Sin fallback a DIRPRODUC1. ConnectionAPI ignora `id` y crea con `usuario.Usuario` (`CreadorTareas.cs:320-341`); valida al menos un responsable y fecha ≥ hoy (l.60-89).

## Campos por tarjeta

| Campo | Razor (`Informe.cshtml`) | Flutter (`cierre_op_card.dart`) |
|---|---|---|
| Costo cierre | `$#,###` «Costo OP» (l.21; `Entity/CierresOp.cs:23`) | «Costo Cierre: $ …» es_CO sin decimales (l.406) |
| Presupuesto | `$#,###` «Presu OP» (l.24) | «Presupuesto: …» solo si > 0 (l.414-418) |
| Precio público | `$#,###` «Precio» (l.27) | chip con formato moneda (l.429) |
| Margen | `{Margen}%` (string del SP) (l.30) | `x.x%` con color ≥70 verde, ≥50 ámbar, resto rojo (l.276-318) |
| Foto | `<img>` ancho completo (l.33) | 90×90, ampliable; placeholder con iniciales (l.216-274) |
| Programadas / Cerradas | tabla (l.38-39) | «Programadas», «Cerradas» + **Cumplimiento %** calculado (l.320-353) |
| Unid. Liquidación | siempre (l.40) | badge solo si > 0 (l.471-476) |
| Muestras | siempre (l.41) | **no se pinta** (el modelo la trae: `cierre_op_model.dart:44`) |
| Días atraso | siempre (l.42) | badge solo si > 0, rojo si > 30 (l.460-468) |
| Fecha cierre | `dd/MM/yyyy` (l.43) | `dd/MM/yy` (l.448) |
| Marca / NombreRef | marca + nombre completo (l.88-92) | badge marca + nombre recortado (`split('::')`, antes de «Numero», l.536-545) |
| Código, Proyecto, Nº OP | no se pintan | código (l.124), «Proy n» (l.453-456), `#idOrden` (l.193) |

## Base de datos

- `APP_SRCierresOP @desde,@hasta,@Marca,@Genero,@TipoPrenda,@Auditado` (legacy `UtilRepository.cs:226`; ConnectionAPI `CierreOrdenProduccionRepository.cs:39`). `@Auditado` admite `Si`, `No`, `Si,No`.
- `APP_SRCierresOPRevision @NumeroOP,@Usuario` (legacy `UtilRepository.cs:2326`; ConnectionAPI l.53). Semántica (marca vs alterna): POR CONFIRMAR.
- Permisos legacy: tabla `APP_AccesoModulos (Usuario, CodigoPermiso)` (`ApiBaguer/Mapping/AccesoModuloMapping.cs:10-12`).
- Permisos ConnectionAPI: `Mobile_ObtenerPermisosUsuarioLogin` (árbol módulo/submódulo/permiso, `UsuarioRepository.cs:72`), `Mobile_APP_Usuario_TienePermiso` (`Permisos/PermisosRepository.cs:34`). Si COP1/COP2 existen en el catálogo `Mobile_APP_*` y bajo qué submódulo: POR CONFIRMAR.
- Parámetro `UsuarioAsignaTareaCierreOP` (tabla de parámetros del sistema): valor POR CONFIRMAR.

## Permisos finos: cómo se resuelven hoy

- **Legacy App**: `MenuService.Post(new MenuModel{Permiso=X}, "usuario/validarPermiso")` (p. ej. `GastosPage.xaml.cs:45`); el API (`ApiBaguer/Controllers/UsuarioController.cs:205-215`) consulta `APP_AccesoModulos` y además bloquea por versión, rutero y horas extras.
- **Flutter, patrón principal**: `PermissionHelper.hasPermission(modulo, submodulo, permiso)` sobre el payload de login (`lib/core/utils/permission_helper.dart:41-52` → `lib/domain/auth/entities/user.dart:48-75`); uso real en `auditoria/gastos/pages/legalizar_page.dart:307-325`, `estadisticas/shared/widgets/wms_section.dart:951`. Requiere el código del módulo padre de `OP_CRR` (POR CONFIRMAR) y que COP1/COP2 vengan como permisos de ese submódulo.
- **Flutter, por endpoint**: `POST usuario/validarPermiso {permiso}` → `{status, tienePermiso, permiso}` (`lib/data/tracking/datasources/tracking_api_service.dart:34-38`; `ConnectionAPI/API/Controllers/UsuarioController.cs:224-252`, busca el código como submódulo o permiso en `ObtenerPermisosUsuario`).
- **Servidor**: `IValidadorPermisos` / `IPermisosRepository.TienePermisoAsync` (`Application/Common/Permisos/ValidadorPermisos.cs:7`), usado p. ej. en `ActualizarFechaProrrogaHandler.cs:14`. `marcar-auditado` hoy **no valida permiso** en servidor.

## Dependencias

- Taskmania (`TaskmaniaRepository.crearTarea`, `lib/data/taskmania/repositories/taskmania.dart:263-291`).
- `FiltrosBloc` de `producto/mas_vendido` (compartido con otros submódulos).
- SR-002 (`origin/feature/SR-002`, aún no fusionada en MobileBaguer `dev`) extrae `SearchableBottomSheet` a `producto/shared/widgets/` y modifica `cierre_op_page.dart` (+2 −269) y `fecha_selector.dart` (`firstDate`). En ConnectionAPI SR-002 ya está en `dev`.

## Brechas legacy → Flutter (insumo SR-003)

1. **Permisos fijos en true** (page:53, card:29-30); legacy usa COP1 (filtro y botón Auditado) y COP2 (NotiTarea). Servidor tampoco valida.
2. **Parámetro destinatario roto**: ruta `/Utils/parametro/{x}` no existe (API usa query `nombreParametro`) y la respuesta es `{parametro, valor}`, no string. NotiTarea probablemente falla con 404 (POR CONFIRMAR en dispositivo). Sin fallback `DIRPRODUC1`.
3. **Valores por defecto**: legacy hoy–hoy y `**TODAS**` preseleccionado; Flutter últimos 30 días y obliga a elegir marca/género/prenda, sin «Todas» explícito (solo si `APP_Marcas`/`APP_Genero`/`APP_TipoPrenda` ya traen `**TODAS**`: POR CONFIRMAR).
4. **Sin validación desde ≤ hasta** en Flutter (legacy sí). Flutter limita ambas fechas a hoy; legacy no tiene `MaximumDate` (`CierresOPPage.xaml:67-78` no fija `DateMaximum`).
5. **Muestras** no se ve; **Unid. Liquidación** y **Días atraso** solo si > 0.
6. Auditar: Flutter pide confirmación y bloquea el botón; legacy no confirma ni refresca. Ninguno permite desmarcar desde la UI (semántica del SP POR CONFIRMAR).
7. Fecha de la tarea: legacy fecha sin hora (UTC−5); Flutter con hora local.

## Casos edge conocidos

- Legacy pasa `Usuario` desde un `<input hidden>`: el cliente puede auditar a nombre de otro. ConnectionAPI toma el usuario del JWT.
- Legacy no URL-encodea filtros (marcas con `&` o espacios).
- `_getNombreRefCorto` asume el formato `...::desc Numero...`; si no, muestra el nombre completo.
- `_buildPlaceholderImage` hace `codigo.substring(0, 2)`: falla si el código tiene menos de 2 caracteres.

## Archivos clave

- Legacy App: `repos/legacy/App/Supervisor/ViewModel/CierresOPViewModel.cs`, `Pages/CierresOPPage.xaml(.cs)`, `Model/CierresOPModel.cs`, `Helpers/Constantes.cs` (l.56, 78, 149, 317).
- Legacy API: `repos/legacy/ApiBaguer/Controllers/CierresOpController.cs`, `Views/CierresOp/Informe.cshtml`, `Content/js/views/cierresop/informe.js`, `Entity/CierresOp.cs`, `Repository/UtilRepository.cs` (l.222, 2322), `Repository/AccesoModuloRepository.cs:13-25`, `Controllers/ShowRoomController.cs:106-125`, `Controllers/TasmaniaController.cs:441`.
- Flutter (`origin/dev`): `lib/presentation/modules/pcc/cierresOP/{pages/cierre_op_page.dart, widgets/cierre_op_card.dart, widgets/cierre_op_shimmer.dart, bloc/*}`, `lib/data/cierre_op/*`, `lib/domain/cierre_op/*`, `lib/data/api_services/pcc/cierre_op_acciones_api_service.dart`, `lib/core/utils/permission_helper.dart`.
- ConnectionAPI (`origin/dev`): `API/Controllers/Produccion/CierresOPController.cs`, `Application/Features/Produccion/{ConsultarCierresOP,MarcarAuditadoCierreOP}/`, `Infrastructure/Persistence/Repositories/Produccion/CierreOrdenProduccionRepository.cs`, `API/Controllers/UtilsController.cs`, `API/Controllers/UsuarioController.cs:224-252`, `API/Controllers/TaskmaniaController.cs:99`.

> Actualizado: 2026-11-10
