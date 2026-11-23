# Plan · PBX-001 · Estadística Recaudo: agregar la vista PBX con el informe de llamadas de cobranza

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/PBX-001-pbx-recaudo.html` · **Aprobado:** 2026-11-13
> **Linaje:** `feature/PBX-001` nace de `dev` por repo: `flutter/ConnectionAPI` → `dev`, `flutter/MobileBaguer` → `dev`. Tren: —.
> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Depende de:** ninguna
> **Reparto:** una persona

## Restricciones

- La vista Recaudo de Estadística Recaudo se ve y se comporta igual que hoy: mismo bloc, mismas tarjetas, mismo refresco.
- Gastos y CEDI no se tocan: el menú flotante se copia (D12), no se extrae.
- El endpoint de recaudo existente (`GET api/estadisticas/Cartera/recaudo`) no cambia.
- No se crean ni modifican parámetros del sistema; `IPSERVIDORIVR` e `IPSERVIDORIVR_ANTERIOR` solo se leen, y sus valores no salen en ninguna respuesta ni log de nivel informativo.
- Fuera de este plan (spec §4): Reestructuración, SMS, cifras en vivo de colas y troncal, permiso propio, cambios en legacy, diseño de tablet.
- Sin dependencias nuevas de paquetes en ninguno de los dos repos.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En Estadística Recaudo, un ícono de menú en la barra superior despliega un menú flotante con las opciones «Recaudo» y «PBX»; la opción activa se ve resaltada.» | T2 |
| ««Recaudo» muestra la pantalla actual de Estadística Recaudo sin cambios.» | T2 |
| ««PBX» muestra, en este orden: la tarjeta Colas (extensión y nombre de cada cola), la tarjeta Llamadas IVR (Timbrando y Hablando), el filtro de rango de fechas, la tarjeta Informe Llamadas y la tarjeta Flujo Llamadas.» | T1, T3 |
| «Informe Llamadas agrupa los resultados por cola (Jurídico, Ordinaria, Sin cola), con el nombre del resultado y su cantidad, con los textos tal como los envía el servidor de voz; Flujo Llamadas lista cada opción del menú telefónico con su cantidad.» | T1, T3 |
| «PBX abre con el rango de hoy a hoy y vuelve a consultar al aplicar otro rango o al deslizar hacia abajo.» | T3 |
| «Mientras consulta, PBX muestra tarjetas de carga y el texto «Consultando el servidor de llamadas. Puede tardar hasta 2 minutos.»» | T3 |
| «Si el servidor de voz no responde en 120 segundos o responde vacío, PBX muestra «Error al cargar datos» y «El servidor de llamadas no respondió. Intenta de nuevo.», con el botón «Reintentar».» | T1, T3 |
| «Si el rango no tiene llamadas, Informe Llamadas muestra «No hay llamadas en este rango de fechas.» y Flujo Llamadas muestra «Sin opciones elegidas en este rango.»» | T1, T3 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1, T2 | T1 ∥ T2 | T1: request a DEV con 12-nov devuelve las cifras de spec §3; T2: el menú alterna Recaudo/PBX y Recaudo se ve igual |
| 2 | T3 | — | Recorrido de los estados del mockup en la app contra el endpoint de T1 en DEV |

---

### Task 1: Endpoint del informe PBX en ConnectionAPI
**Repo:** `flutter/ConnectionAPI`
**Bloqueada por:** ninguna
**Ejecutor:** opus · servicio externo lento, conversión de HTML y casos borde (vacío, sin etiqueta, timeout)
**Qué entrega:** Un usuario autenticado consulta el informe PBX de un rango de fechas y recibe en JSON las colas de la central, la troncal, el informe de llamadas por cola y el flujo del menú telefónico, con los datos del servidor de voz. Si el servidor de voz no responde en 120 segundos o el informe llega vacío, recibe un 504 con un mensaje claro en lugar de una respuesta rota.
**Files:**
- Create: `Application/Common/Interfaces/Services/IServidorVozService.cs` — interfaz: obtener colas; obtener informe de llamadas por rango
- Create: `Infrastructure/Services/ServidorVozService.cs` — `HttpClient` con timeout 120 s; URL base de cada servicio leída con `IParametroService` (`IPSERVIDORIVR_ANTERIOR` + `ws_colas.php`, `IPSERVIDORIVR` + `ws_informe_llamadas.php`); POST form-urlencoded
- Create: `Application/Features/Cartera/ObtenerInformePbx/{ObtenerInformePbxQuery,ObtenerInformePbxHandler,ObtenerInformePbxQueryValidator}.cs` — query `desde`/`hasta`, handler que llama al servicio y convierte el HTML, validador (`desde` ≤ `hasta`, ambas requeridas)
- Create: `Application/Features/Cartera/ObtenerInformePbx/InformePbxDto.cs` — forma de la respuesta
- Create: `Application/Common/Exceptions/ServidorVozSinRespuestaException.cs` — se mapea a 504
- Modify: `API/Middlewares/ExceptionHandlingMiddleware.cs` — caso 504 para la excepción nueva
- Modify: `API/Controllers/Estadisticas/CarteraController.cs` — `[HttpGet("pbx")]` con `[Authorize]`
- Modify: `API/Extensions/ApplicationServicesExtension.cs` — `AddHttpClient<IServidorVozService, ServidorVozService>` con timeout 120 s
**Contrato:**
- `GET api/estadisticas/Cartera/pbx?desde=2026-11-12&hasta=2026-11-12` · `[Authorize]` (D9) · 200:
```json
{ "colas": [{ "extension": "9017", "nombre": "JURIDICO" }],
  "troncal": { "timbrando": null, "hablando": null },
  "informe": [{ "grupo": "JURIDICO", "estados": [{ "nombre": "Cliente no contesto", "cantidad": 12333 }] },
              { "grupo": "SIN COLA", "estados": [{ "nombre": "", "cantidad": 82 }] }],
  "flujo": [{ "opcion": "Estado Cuenta", "cantidad": 384 }] }
```
  Se envuelve en el formato de respuesta estándar que ya usa `GET api/estadisticas/Cartera/recaudo`.
- Reglas de conversión: en `total_llamadas`, cada `<tr><th>X</th></tr>` abre el grupo X y cada `<tr><td>A</td><td>N</td></tr>` siguiente agrega el estado A con cantidad N a ese grupo; en `flujo_llamadas`, cada `<tr><td>A</td><td>N</td></tr>` es una opción. Textos con entidades HTML decodificadas y espacios recortados; sin cambiar mayúsculas ni tildes (spec §3.3). Cantidad no numérica → 0. Sin librería de HTML nueva.
- Error: timeout, error HTTP o cuerpo vacío del informe → 504 con mensaje «El servidor de llamadas no respondió. Intenta de nuevo.» Si el informe llega bien formado pero sin filas → 200 con `informe` y `flujo` vacíos (estado vacío de la app). Si falla solo el servicio de colas → 200 con `colas` vacía (no tumba el informe).
- `troncal` siempre con `null` en los dos campos (D16).
**Costura de prueba:** el repo no tiene proyecto de pruebas: verificación manual por request contra DEV.
**Verificación:**
1. `GET .../pbx?desde=2026-11-12&hasta=2026-11-12` con token de DEV → colas 9002/9017/9018; JURIDICO 12333/1140/176/6283; ORDINARIA 18920/2794/396/9526; SIN COLA `""`/82; flujo 384/103/80/99 (spec §3.3–3.5).
2. Sin token → 401.
3. `desde` > `hasta` → 400.
4. Un rango que el servidor no alcance a responder (p. ej. 11-nov, que tardó 100 s en legacy) o el parámetro apuntando a una URL inexistente en local → 504 con el mensaje.
5. Comprobar y anotar en la evidencia: (a) que el servidor de `ConnectionAPI` en DEV alcanza las dos URLs (incógnita 2, OPS-PBX-001-1); (b) que dos rangos distintos devuelven cifras distintas (incógnita 3). Si (b) falla, parar y reportar: es dato de negocio.
- [x] Hecha · evidencia: API local en `Development` (base `.119`), token de prueba local: 12-nov → 200 en 21–31 s con las cifras exactas de spec §3.3–3.5; sin token → 401; `desde` > `hasta` → 400; 10-nov → solo SIN COLA 34 y flujo vacío; 11-nov → JURIDICO 2001/414/22/1323 (incógnita 3 resuelta: el rango cambia las cifras). 504 no reproducible contra el servidor real (respondió a tiempo); cubierto por programa descartable con handler HTTP falso (timeout, cuerpo vacío/ilegible/>2 MB, HTTP 500, regex timeout). Revisión dos ejes: sin P0; P1 corregidos (timeout de regex → 504 y tope de 2 MB; cualquier falla de colas → colas vacía). P2 anotados: sin tope de rango de fechas, falta `ProducesResponseType(500)`, el conversor conoce el HTML del proveedor desde Application. El formato de respuesta es el DTO plano, igual que `/recaudo` (no hay envoltorio). Sin proyecto de pruebas en el repo. **Pendiente:** (a) alcance desde el servidor DEV desplegado (OPS-PBX-001-1); desde esta máquina sí alcanza.

### Task 2: Menú flotante Recaudo / PBX en Estadística Recaudo
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · pantalla
**Qué entrega:** En Estadística Recaudo aparece un ícono de menú en la barra superior que abre el menú flotante de Gastos con las opciones Recaudo y PBX, con la opción activa resaltada. Recaudo muestra la pantalla de hoy sin cambios y PBX muestra por ahora una vista vacía.
**Files:**
- Create: `lib/presentation/modules/cartera/estadistica_recaudo/widgets/estadistica_recaudo_menu_widget.dart` — copia de `GastosMenuWidget` (`lib/presentation/modules/auditoria/gastos/widgets/gastos_menu_widget.dart`) con dos opciones: «Recaudo» (`Icons.insights`, `AppColors.brand300`) y «PBX» (`Icons.phone_in_talk`, `AppColors.info400`)
- Modify: `lib/presentation/modules/cartera/estadistica_recaudo/pages/estadistica_recaudo_page.dart` — vista activa (Recaudo por defecto) y menú abierto/cerrado; ícono en `actions` del AppBar igual al de Gastos (`Icons.menu`/`Icons.close`, rotación 45°, `brand400`, 26); body en `Stack` con la vista activa y el menú encima; el contenido actual de Recaudo se extrae tal cual a un método o widget propio y conserva su estado al volver (`IndexedStack` o equivalente)
**Contrato:** visual del mockup, estados «Recaudo (vista actual)» y «Menú abierto»; valores del menú calcados del de Gastos (overlay negro 60 % con blur 5, columna arriba a la derecha, top 70 / right 16, círculos de 56, etiqueta a la izquierda, animación `elasticOut`). Tocar fuera del menú lo cierra. El título del AppBar no cambia.
**Costura de prueba:** verificación manual en emulador o dispositivo (el repo no tiene tests de widget de esta pantalla).
**Verificación:** abrir Estadística Recaudo → se ve igual que en `dev` más el ícono; abrir el menú → dos opciones con Recaudo resaltada; elegir PBX → vista vacía y PBX resaltada en el menú; volver a Recaudo → mismo contenido y misma posición de scroll, sin nueva consulta.
- [ ] Hecha · evidencia: código en `eb492c9e`; `flutter analyze` sin errores ni warnings (solo infos `withOpacity` preexistentes); revisión en dos ejes sin P0, un P1 corregido (atrás cierra el menú, como en Gastos). **Pendiente:** verificación manual en dispositivo (no hay emulador en esta máquina). P2 anotados: flags `*Selected` y callbacks opcionales heredados de Gastos; la página acumula navegación, menú y Recaudo.

### Task 3: Vista PBX con el informe de llamadas
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1, T2
**Ejecutor:** sonnet · pantalla y capa de datos con patrón existente
**Qué entrega:** Al elegir PBX en Estadística Recaudo, la persona ve las colas, las llamadas IVR, el filtro de fechas en hoy a hoy y el informe y flujo de llamadas de ese rango. Puede cambiar el rango o deslizar para volver a consultar, y ve un estado de carga mientras el servidor de voz responde, un aviso con «Reintentar» si no responde y un mensaje si no hay llamadas.
**Files:**
- Create: `lib/domain/cartera/entities/informe_pbx_entity.dart` — colas, troncal, informe por grupo, flujo
- Create: `lib/domain/cartera/repositories/informe_pbx_repository.dart` — interfaz
- Create: `lib/domain/cartera/usecases/get_informe_pbx_usecase.dart` — parámetros `desde`, `hasta`
- Create: `lib/data/cartera/models/informe_pbx_model.dart` — `fromJson` del contrato de T1
- Create: `lib/data/cartera/datasources/informe_pbx_api_service.dart` — `GET estadisticas/Cartera/pbx` con `receiveTimeout` de 130 s por request (mayor que los 120 s del backend, D15)
- Create: `lib/data/cartera/repositories/informe_pbx_repository_impl.dart`
- Create: `lib/presentation/modules/cartera/estadistica_recaudo/bloc/pbx/{pbx_bloc,pbx_event,pbx_state}.dart` — estados inicial, cargando, con datos, vacío, error
- Create: `lib/presentation/modules/cartera/estadistica_recaudo/widgets/pbx/` — tarjetas Colas, Llamadas IVR, Informe Llamadas, Flujo Llamadas sobre `StatCardContainer`
- Modify: `lib/presentation/modules/cartera/estadistica_recaudo/pages/estadistica_recaudo_page.dart` — la vista PBX de T2 pasa a ser la vista real; el bloc PBX se crea al abrir PBX por primera vez
- Modify: `lib/core/di/service_locator.dart` — registro junto al de `EstadisticaRecaudoBloc` (~L1891-1900), en el flavor empresa
- Create: `test/presentation/cartera/pbx_bloc_test.dart` — `bloc_test` + `mocktail`
**Contrato:** consume el de T1. Orden de la vista: Colas, Llamadas IVR, `DateRangeFilter` de `cartera/Externos/widgets/date_range_filter.dart` (reutilizado, no copiado), Informe Llamadas, Flujo Llamadas. Rango inicial hoy a hoy (D10). Textos del servidor tal cual; estado con nombre vacío sin etiqueta (D13); `null` en troncal se muestra «—»; cantidades con separador de miles `es_CO`. Carga: tarjetas shimmer de la pantalla + texto de spec §2. Error (504, timeout o cualquier fallo): el error de la pantalla con «Error al cargar datos», «El servidor de llamadas no respondió. Intenta de nuevo.» y «Reintentar» con el mismo rango. Vacío: textos de spec §2 en Informe y Flujo, con Colas e IVR visibles. Un error en PBX no afecta el estado del bloc de Recaudo.
**Costura de prueba:** `test/presentation/cartera/pbx_bloc_test.dart`: con el usecase simulado, cargar → [cargando, con datos]; respuesta con informe y flujo vacíos → [cargando, vacío]; fallo → [cargando, error]; reintentar repite el rango anterior. Más un test del modelo con el JSON del contrato de T1 (12-nov) que verifica SIN COLA con nombre vacío y cantidad 82.
**Verificación:** `flutter test test/presentation/cartera/pbx_bloc_test.dart` en verde; en la app contra DEV, recorrer los estados del mockup: datos (rango 12/11/2026, cifras de spec §3.3–3.5), cambio de rango, deslizar, error (apuntando a un rango que tarde o con la red cortada) y vuelta a Recaudo sin cambios (spec §3.7).
- [ ] Hecha · evidencia: código en `257bfc75`; 30 tests nuevos en `test/presentation/cartera/` (bloc 9, modelo 5, datos 4, vista 12; fixtures reales del 10, 11 y 12-nov) en verde; suite completa 262/262; `flutter analyze` sin errores ni warnings. Tests agregados con `git add -f` como los otros 32 del repo (`test/` está en `.gitignore`). Revisión dos ejes sin P0 ni P1. **Pendiente:** recorrido en la app contra DEV (no hay emulador en esta máquina). P2 anotados: el `DateRangeFilter` reutilizado se oculta tras Aplicar y la vista lo remonta (parpadeo ~1,3 s, sin test) y muestra sus SnackBar propios («Mostrando todos los datos disponibles» al Limpiar); texto nuevo «Sin colas disponibles.» si colas llega vacía; cualquier falla, incluido 401 o un error de programación, muestra el aviso del servidor; deslizar no espera la respuesta; sin `CancelToken`; tests de bloc con esperas por tiempo.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-PBX-001-1 | Confirmar que el servidor de `ConnectionAPI` en DEV y en PROD alcanza las URLs de `IPSERVIDORIVR` e `IPSERVIDORIVR_ANTERIOR` (DEV se comprueba en T1) | arquitecto | antes |
| OPS-PBX-001-2 | Arreglar el acceso de esta máquina a GitHub (`git fetch` responde «Repository not found») para crear `feature/PBX-001` desde `origin/dev` | arquitecto | antes de T1 |

## Riesgos residuales

- La conversión depende del HTML que arma el servidor de voz; si cambia su formato, el informe sale vacío o incompleto. No hay pruebas automáticas en `ConnectionAPI` que lo detecten.
- Si el servidor de voz no respeta el rango de fechas (incógnita 3), el filtro no tiene efecto; T1 lo comprueba y, si falla, se reporta antes de seguir.
- Los rangos largos pueden pasar de 120 s de forma sistemática; la persona verá el aviso de error en vez de datos.

## Ajustes post-entrega

### 2026-11-17 · Diseño de la vista PBX: filtro con menos color y tarjetas más compactas
**Pedido:** la sección «Filtrar por Rango de Fechas» tenía mucho color y `StatCardContainer` ocupaba mucho espacio.
**Decidido con el arquitecto:** filtro propio solo para PBX (el `DateRangeFilter` de Externos no se toca) y tarjetas compactas solo en PBX (Recaudo conserva su tamaño).
**Cambio:**
- Create: `widgets/pbx/pbx_filtro_fechas.dart` — `PbxFiltroFechas`, una fila neutra «📅 dd/mm/aaaa → dd/mm/aaaa ✎»; al tocarla abre el calendario y, al confirmar con «Aplicar», consulta ese rango. Sin «Aplicar Filtro» ni «Limpiar». Con esto desaparecen los P2 de T3 sobre el parpadeo y los SnackBar propios del filtro.
- Modify: `widgets/stat_card_container.dart` — `StatCardCompacto` (InheritedWidget): bajo él, el contenedor usa padding 12, ícono 20 y 10 px alrededor del divisor; sin él, igual que antes (20, 24, 16).
- Modify: `widgets/pbx/pbx_view.dart` — usa `PbxFiltroFechas`, envuelve la columna en `StatCardCompacto`, separación entre tarjetas de 8 a 4 px; pasa a `StatelessWidget` (sin `GlobalKey`).
- Modify: `widgets/pbx/pbx_ivr_card.dart` — ícono y cifra en fila (ajuste del arquitecto, conservado).
**Evidencia:** MobileBaguer `041c428e`, pusheado a `feature/PBX-001`. `pbx_view_test.dart`: 4 tests nuevos (confirmar rango → `PbxCargar` 12-nov; cerrar el calendario no consulta; PBX compacto con padding 12; `StatCardContainer` fuera de PBX con padding 20). Suite completa 266/266; `flutter analyze` sin errores ni warnings. **Pendiente:** verlo en dispositivo (junto con la verificación de T2 y T3).
**Nota:** 4 archivos de producto (uno más que el límite de `/fix`), aceptado porque el archivo nuevo lo eligió el arquitecto.

### 2026-11-17 · Filtro de fechas en la parte superior de la vista PBX
**Pedido:** el arquitecto pide el filtro de fechas arriba de la vista.
**Cambio:** `widgets/pbx/pbx_view.dart` — con datos, el orden pasa a filtro, Colas, Llamadas IVR, Informe, Flujo (en carga y error el filtro ya iba primero). Se aparta del orden de spec §2 y D16 (Colas, IVR, filtro…) por decisión del arquitecto; la spec no se edita.
**También:** el test de la vista toma el texto de carga que el arquitecto acortó en `f7b510a4` («Consultando el servidor de llamadas.»); ese commit había dejado 2 tests en rojo. El texto también se aparta de spec §2.
**Evidencia:** MobileBaguer `7919efb9`, pusheado. Test de orden actualizado; suite completa 266/266; `flutter analyze` sin errores ni warnings. **Pendiente:** verlo en dispositivo.
