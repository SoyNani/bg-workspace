# PCC / Corte — mapa general del legacy (todos los flujos)

> Ampliación del reconocimiento. El detalle de «Producciones en Corte» (`PCCC`) está en `PCC_COR.md`. Lo no verificado va marcado POR CONFIRMAR. Conteos de pantallas y endpoints obtenidos por lectura de código, no ejecución.

Rutas base: legacy App `repos/legacy/App/Supervisor/` (Pages, ViewModel), API `repos/legacy/ApiBaguer/` (Controllers, Repository). Destino: `repos/flutter/MobileBaguer/lib/presentation/modules/pcc/` y `repos/flutter/ConnectionAPI/API/Controllers/Produccion/`.

## Resumen

| Flujo | Código legacy | Pantallas | Escribe | Estado en Flutter/ConnectionAPI | Depende de |
|---|---|---|---|---|---|
| Producciones en Corte | `PCCC` | 1 | No | Ausente | Nada |
| PCC Op por Cerrar | `PCCO` | 1 (vista web Razor `ShowRoom/InformePCC`; POR CONFIRMAR que se abre en WebView) | No | Ausente | Nada |
| Cierres OP | `CIOP` | 1 (vista web `CierresOp/Informe`) | Sí (marcar auditado) | Completo (`pcc/cierresOP`, `CierresOPController`) | Permisos `COP1` y botones |
| Tracking de producción | `PRTR`, `TRAC`, `TRIP`, `TRAV` | 3 páginas + 4 popups | Sí | Parcial | Ficha técnica, SIPO-insumos (lectura) |
| Rutero producción | `RUTP` | 2 + popups | Sí | Completo, con extras (encuestas/checklist) | Tracking (conversación/foto de visita) |
| Ejecución día rutero | `RUEP` | 1 | Sí (lee ejecución) | Completo | Rutero |
| Estadísticas de producción | `PRES`, `ESPX` | ~5 (menú con pestañas Procesos/Por Llegar, gráfica) | No | Ausente | Nada |
| Inventario producción | `PINV` | 1 | No | Ausente | Nada |
| Insumos Corte (corte interno/externo) | `PKCO` (pestaña dentro de `PKIN`) | 1 | Sí | Ausente | Picking Insumos (vive en su `SipoTabbedPage`) |
| Picking Insumos / SIPO | `PKIN` (+`SPGN`, `ISAU`, `ISEI`, `ISTC`) | ~9 (picking, detalle, ubicar, localizar, historia, mantenimiento x2, sin ubicación) | Sí | Ausente (solo lectura `sipo-insumos` dentro de Tracking) | CEDI/WMS (`cedi/*`) |

Fuera de alcance por nombre pero cercanos: Stock Colas (`PSTC`, SP `APP_PRODUCTOStockColas`) y Recogidas coordinadora (`RECO`) son «Producción» sin PCC/Corte en el nombre; no mapeados. Cortesías (`SCOR`) NO tienen relación con «Corte» (son salidas de cortesía).

## Por flujo

### 1. Producciones en Corte (`PCCC`)
- Propósito: lista proyectos PCC abiertos/cerrados en corte. Solo consulta.
- Pantallas: 1. API: `ShowRoom/PCCCorte` y `ShowRoom/PCCCorteCerrados`. SPs: `APP_SRPCCCorte`, `APP_SRPCCCorteCerrado`. Ver `PCC_COR.md`.
- Flutter/ConnectionAPI: ausente. Dependencias: ninguna.

### 2. PCC Op por Cerrar (`PCCO`)
- Propósito: informe de OP de PCC pendientes de cierre, con filtros (fechas, marca, género, tipo de prenda) y resumen.
- Pantalla: `Pages/ShowRoomPccOpPorCerrarPage.xaml`, VM `ShowRoomPccOpPorCerrarVM.cs`. Solo consulta.
- API (ShowRoomController): `ShowRoom/FiltrosPccOp` (filtros) y `ShowRoom/InformePCC` (GET, vista Razor `Views/ShowRoom/InformePCC.cshtml`, no JSON; la constante `PAGE_SHOWROOM_PCC_OP_CIERRES` sugiere que se abre como página web). SPs: `APP_SRCerrarOP` y `APP_SRCerrarOPResumen` (params fechaDesde, fechaHasta, marca, genero, tipoPrenda). Entidades `PccOpPorCerrarEntity`, `PccOpPorCerrarResumenEntity`.
- Flutter/ConnectionAPI: ausente (los SPs `APP_SRCerrarOP*` no aparecen en ConnectionAPI). El destino exigirá JSON nativo, no vista Razor.
- Dependencias: ninguna; muy parecido en forma a Cierres OP (mismos filtros). Podría compartir widgets de filtros con `cierresOP`.

### 3. Cierres OP (`CIOP`)
- Propósito: informe de cierres de OP con acción de marcar como auditado.
- Pantalla: `CierresOPPage` (+ `CierresOPViewModel`). API: `CierresOp/Informe` (vista), `AuditadoCierreOp`. SPs: `APP_SRCierresOP`, `APP_SRCierresOPRevision`. Permisos de botones: `MODULO_CIERRES_OP_BOTON_AUDITADO`, `..._NOTITAREA`, `COP1`.
- Flutter/ConnectionAPI: completo. `pcc/cierresOP` + `CierresOPController` (`GET cierres-op`, `POST marcar-auditado`). Código de submódulo `OP_CRR`. Verificar paridad de la acción «Notitarea»: POR CONFIRMAR.
- Dependencias: ninguna.

### 4. Tracking de producción (`PRTR`, `TRAC` aprobar costos, `TRIP` info proyecto, `TRAV` avanzar)
- Propósito: seguimiento de un proyecto por proceso: flujo, costos, historia, mensajes, fotos, control de cierre, prórroga, ficha técnica.
- Pantallas: `ProduccionTrackingPage`, `ProduccionTrackingCostosPage`, `ProduccionTrackingMensajes`, `ProduccionTrackingEjecutadoPopup` y popups Desglose, Fotos, Insumos. Escribe (historia, costos, avanzar proceso, fotos, mensajes, aprobaciones, prórroga). Foto con cámara.
- API (`ProduccionController`, ~40 rutas `Produccion/Tracking*`): General, HistoriaAgregar, Fotos, Costos, AprobarCostos, RechazarCostos, RequerirAprobarCostos, Flujo, CostosModificar, PrecioPublicoModificar, CostosPendientes, MensajesMostrar/Agregar, FlujoAvanzar, FlujoFoto Agregar/Borrar/Mostrar, GenerarFichaTecnica, TrakingProyectoCargarCostosEjecutados, TrakingCargarInfoControlCierre, TrakingAprobarControlCierre, Cargar/ActualizarFechaProrroga, `cargarTallas`, `cargarColores`, `cargarDesglose`, `agregarLineasDesglose`, `borrarLineaDesgloce`, `ConsultarEstructuraDeTracking(Ejecutado)`, `TrackingValidaPermisoEdicion`, `ObtenerFichaTecnica`. SPs: `APP_PCCMaestroProyectos`, `...ProyectosImagenes(Agregar/Eliminar)`, `APP_PCCTrackingGeneral`, `...Historia(Agregar)`, `...Costos`, `...CostosRechazar`, `...SolicitudAprobacionRequerir`, `...CostosPendientesAprobar`, `...CostosModificar`, `...PrecioPublicoModificar`, `...Flujo`, `...Avanzar`, `...Conversacion(Mostrar/Agregar)`, `...Ejecucion`, `...ControlCierre(Consulta/Aprobar/Mensaje)`, `...FechaProrroga(Actualizar)`, `...EstadoAprobacion`, `APP_PCCImagenesProcesos(Agregar/Mostrar/Eliminar)`, `APP_PCCTrankingEstructura`, `APP_PCCTrankingSIPO`.
- Flutter/ConnectionAPI: parcial-alto. `TrackingController` cubre general, costos (valor negociado, aprobar, rechazar, solicitar, pendientes), historia, conversación, control de cierre, prórroga, ficha técnica, avanzar, responsable, fotos de proceso, `sipo-insumos`. Posible faltante: desglose por tallas/colores (`cargarTallas/Colores/Desglose`, `agregarLineasDesglose`, `borrarLineaDesgloce`) sin equivalente visible en Flutter (solo la palabra «desglose» aparece en malla horaria); `ConsultarEstructuraDeTracking`: POR CONFIRMAR. Detallar paridad ruta a ruta antes de abrir un REQ.
- Dependencias: ficha técnica, prórroga y aprobaciones (permisos `TRAC`, `TRAV`); Rutero producción consume su conversación/foto.

### 5. Rutero producción (`RUTP`) y Ejecución día (`RUEP`)
- Propósito: planear y ejecutar la ruta de visitas del auditor PCC a bodegas/talleres; ver cumplimiento diario.
- Pantallas: `RuteroProduccionPage`, `ContenidoRutaProduccionPage` (+ `ListConsolidarRuteroPopup`), `EjecucionDiaRuteroProduccionPage`. Escribe (agregar ruta, aprobar, iniciar/fin visita, borrar).
- API (`RuteroProduccionController`, 14 rutas `ruteroProduccion/*`) y `Produccion/ResponsableBodega`, `InfoProyectosProduccion`, `VerificarMensajeOFoto`. SPs: `APP_PCCRuteroBodegasMostrar`, `APP_PCCRuteroBodegasAuditor`, `APP_PCCRuteroVisitasDia`, `APP_PCCRuteroBodegasProcesosTalle`, `APP_PCCTrackingConversacion_VisitaDia`.
- Flutter/ConnectionAPI: completo y con extras (encuestas/checklist en `EncuestaController`); rutas equivalentes presentes (`RuteroProduccionController`, `EjecucionDiaController`). Códigos de submódulo `RUTERO_PCC`, `EJE_DIA`.
- Dependencias: Tracking (conversación/foto vía visita), Encuestas.

### 6. Estadísticas de producción (`PRES`, `ESPX`)
- Propósito: indicadores de la empresa de producción por tipo, proceso, responsable, proveedor, marca, tipo de prenda y proyecto; vista «Por llegar» con fechas; gráfica.
- Pantallas: `ProduccionEstadisticasPage`, `ProduccionEstadisticasMenu` (pestañas `ProduccionEstadisticaXamarinPage`, `ProduccionEstadisticasPorLlegar`), `GraficaProduccionEstadistica`. Solo consulta.
- API (`ProduccionEstadisticasController`, ~12 acciones; varias son vistas Razor y otras JSON): `ProduccionEstadisticasProcesos(Xamarin)`, `...ProcesosDetalle`, `...ProcesosPorLlegar`, `...ProcesosDetallePorLLegar`, `...EmpresaPorLlegar`, `...EmpresaDetallePorLlegar`, `PCCEstadisticaEmpresaTipoProyectoPorLlegar`. SPs: `APP_PCCTrackingEsdisticaEmpresa` y variantes (`...procesos`, `...Tipos`, `...Responsable`, `...TipoPrenda`, `...Marca`, `...Proveedor`, `...Proyecto`, `_PorLlegar`, `...Marca_PorLlegar`, `...TipoPrenda_PorLlegar`, `...Proyecto_PorLlegar(Marca/TipoPrenda/TipoProyecto)`), nombre con la errata «Esdistica».
- Flutter/ConnectionAPI: ausente. Es el flujo más grande en SPs (~18). Hay una pantalla Xamarin y otra web duplicadas (decidir cuál migrar; POR CONFIRMAR cuál está en uso).
- Dependencias: ninguna técnica.

### 7. Inventario producción (`PINV`)
- Propósito: listado del inventario de producción. Solo consulta, 1 pantalla (`ProduccionInventarioPage`). API `ProduccionEstadisticas/ProduccionInventario` (JSON), SP `APP_PCCInventario`. Flutter: ausente. Sin dependencias.

### 8. Insumos Corte (`PKCO`)
- Propósito: mandar un proyecto con insumos listos a corte interno o externo (taller con NIT), con confirmación.
- Pantalla: `InsumosCortePage` (+`InsumosCorteViewModel`), como pestaña «Corte» de `SipoTabbedPage` solo si el usuario tiene `PKCO`. Lista proyectos pendientes con buscador y pull-to-refresh; para externo exige elegir proveedor.
- API: `produccion/ListarProyectosCorteTaller` (SP `APP_CEDIPickingPCC_Taller`), `Produccion/EnviaraCorteProyecto` (SP `APP_CEDIPickingPCC_Taller_aprobar :usuario, :TipoCorte, :IdDetalle, :NitTaller`; TipoCorte 1 interno, 2 externo), `produccion/ListarPropveedorExternoCorteTaller` (SP `APP_PCCCorteExternoProveedor`). Escribe. Tras enviar, quita el ítem y recarga.
- Flutter/ConnectionAPI: ausente. Dependencias: vive dentro del contenedor SIPO; en Flutter se puede separar como pantalla independiente con permiso `PKCO`. Los datos que consulta los produce el picking de insumos (no la operación en sí).

### 9. Picking Insumos / SIPO (`PKIN`)
- Propósito: preparar y despachar insumos de un proyecto/OP desde bodega con picking por pasillos, guardar la SIPO (salida), reimprimir, ubicar insumos y mantenerlos.
- Pantallas (~9): `SipoTabbedPage` (contenedor con pestañas), `PickingInsumosPage`, `DetalleSipoPage`, `SipoUbicarPage`, `InsumosLocalizarPage`, `InsumosHistoriaReferenciaPage`, `InsumosMantenimientoPage`, `InsumosMantenimientoItemsPage`, `ItemsSinUbicacionSipo`; incluye escaneo de códigos de barras e impresión (`cedi/getImpresora`, `reImprimirSipo`). Escribe.
- API (`ProduccionController`): `produccion/dataPickingSIPO`, `bodegasSipo`, `dataPickingSipoDetalle`, `PickingSipoFlujoPasillos`, `ActualizaCantidadSipo`, `guardarSipo`, `reImprimirSipo`, `BuscarUbicacionesPorReferenciaInsumos`; más `cedi/*` (WMS) para ubicar. SPs: `APP_CEDIPickingPCC`, `APP_CEDIPickingPCCBodegas`, `APP_CEDIPickingPCCDetalle`, `APP_CEDIPickingPCCFlujoPasillos`, `BERP_WMSBuscarReferenciaPCC`.
- Flutter/ConnectionAPI: ausente (existe CEDI/WMS genérico en Flutter, y `sipo-insumos` solo de lectura en Tracking). Dependencias: CEDI/WMS (ubicaciones, impresión, escaneo); Insumos Corte lo envuelve.

## Dependencias entre flujos (grafo corto)
- Independientes y solo lectura: Producciones en Corte, PCC Op por Cerrar, Estadísticas, Inventario producción.
- Cierres OP, Tracking, Rutero, Ejecución día: ya en Flutter; solo falta cerrar brechas de Tracking (desglose).
- Insumos Corte necesita SIPO en el legado solo por la navegación (pestaña); no comparte llamadas HTTP con el resto de SIPO.
- SIPO depende de CEDI/WMS.

## Propuesta de puesta en producción por separado (sujeta a decisión del arquitecto)
1. **Lote A, lectura simple y sin dependencias** (cada uno desplegable solo): Producciones en Corte (`PCC_COR`), PCC Op por Cerrar, Inventario producción. Reusan widgets de listas y filtros ya existentes (`cierresOP`).
2. **Lote B, lectura con muchos SPs**: Estadísticas de producción (primero «Procesos», luego «Por llegar» y gráfica; elegir entre la versión Xamarin y la web).
3. **Lote C, cierre de brechas**: Tracking (desglose tallas/colores y estructura), comparar paridad de Cierres OP.
4. **Lote D, escritura con control**: Insumos Corte (`PKCO`), pequeño pero escribe y requiere SPs y permiso; sin SIPO completo.
5. **Lote E, grande**: Picking Insumos/SIPO con escaneo, impresión y WMS; el de mayor riesgo, último.
Los lotes A y B se pueden entregar en paralelo; E depende de que CEDI/WMS esté estable en Flutter. Rutero, Ejecución día, Cierres OP y la mayor parte de Tracking ya existen y no requieren REQ nuevo salvo auditoría de paridad.

## Incógnitas
- Cuerpo de todos los SPs `APP_SR*`, `APP_PCC*`, `APP_CEDIPickingPCC*`: no están en los repos.
- Si PCCO, Cierres OP y Estadísticas (versión web) se muestran en WebView o se dibujan nativos: POR CONFIRMAR leyendo el code-behind de cada página.
- Qué permisos/códigos de submódulo deben crearse en BD para cada flujo nuevo (`PCC_COR` y los demás).
- Paridad real de Tracking y Cierres OP contra el legado: no se hizo comparación ruta a ruta.
