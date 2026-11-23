# Plan · SR-003 · Cierres OP: nuevo diseño de la pantalla y fecha final con fechas futuras

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/SR-003-cierres-op.html` · **Aprobado:** 2026-11-10
> **Linaje:** `feature/SR-003` nace de `dev`: `flutter/MobileBaguer` → `origin/dev` (`f6cfa120` al planear). Tren: —, va fuera del tren SR-001 → SR-002.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** ninguna
> **Reparto:** una persona

## Restricciones

- **ConnectionAPI no se toca (D8).** `GET api/produccion/cierres-op`, `POST api/produccion/marcar-auditado`, el parámetro de Notitarea y Taskmania se llaman igual que hoy.
- **Domain y data de `cierre_op` no cambian (D8, D9).** Mismos modelo, entidad, usecase y repositorio.
- **Las acciones conservan su lógica (D8):**
  - Auditar sigue con confirmación y queda «Auditado» deshabilitado.
  - Notitarea sigue con su diálogo, sus validaciones y su llamada a Taskmania.
  - Hasta T4 los permisos siguen fijos. T5 los lee del token (D17) y T6 corrige el parámetro de Notitarea (D18).
  - «Volver a intentar» hace lo mismo que hoy (D13).
- **La pantalla no cambia de lugar (D1, ADR-003).** Siguen igual el código `OP_CRR`, la ruta `/cierres-op`, `CierreOpPage` en el router y la inyección de dependencias.
- **Sin archivos barril (D3).** Se borra `cierre_op_exports.dart` y no se crean barriles nuevos; los imports son directos.
- **Lo excluido por la spec §4 queda fuera:** la validación desde ≤ hasta, mover las acciones a capas, Muestras y «Actualizar».
- **No se tocan los widgets de PCC Corte (`producto/pcc_corte/widgets/`).** Si se reusan, es sin modificarlos. SR-002 los cambia en su rama (`titulo` en el vacío y `title` en el error), así que reusarlos tal cual evita otro conflicto.
- **Pruebas:** con `bloc_test` y `mocktail`. `test/` está en `.gitignore`, así que los tests nuevos se agregan con `git add -f`, como en SR-001 y SR-002.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «La pantalla se titula «Cierres OP» y, antes de consultar, muestra los filtros abiertos y un texto de ayuda.» | T2 |
| «Los filtros son «Fecha inicial», «Fecha final», «Marca», «Género», «Tipo de prenda» (con búsqueda) y «Auditado» (Todas, Sí, No), con el botón «Consultar». Marca, Género y Tipo de prenda arrancan en «Todas».» | T1, T2 |
| «El calendario de «Fecha final» deja escoger hasta hoy + 1 año. El de «Fecha inicial», hasta hoy.» | T2 |
| «Al consultar, los filtros se pliegan. En la barra superior aparece un icono de filtros que los abre y los cierra, y debajo una línea pequeña con «N OP encontradas».» | T2 |
| «Cada OP se ve en una tarjeta con los campos de legacy: foto vertical completa a la izquierda, Costo OP, Presu OP, Precio, Margen %, Programadas, Cerradas, Unid. Liquidación, Muestras, Días atraso (también negativos), Fecha cierre, Marca y Nombre ref. Debajo del nombre, en letra pequeña, van Proyecto y #OP. Abajo, una franja con «Auditar» y «Notitarea» (D15, D16).» | T3, T4 |
| «Auditar» y «Notitarea» funcionan como hoy (confirmación, diálogo y tarea), con el nuevo aspecto.» | T1, T3 |
| «Se ven los estados de carga, vacío y error. El de error mantiene «Volver a intentar» y el comportamiento actual.» | T1, T2 |
| «El filtro «Auditado» y el botón «Auditar» solo se ven con el permiso `COP1`, y «Notitarea» solo con `COP2`. Los permisos se leen del token, como en el resto de módulos (D17).» | T5 |
| «Notitarea» crea la tarea asignada al usuario del parámetro `UsuarioAsignaTareaCierreOP`, o a `DIRPRODUC1` si viene vacío (D18).» | T6 |

*T1 es el prefactor que habilita T2 y T3. No entrega un bullet solo, pero cada bullet que toca lo termina T2 o T3.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | La pantalla se ve y funciona igual que en `origin/dev`; `flutter analyze` sin issues |
| 2 | T2, T3 | T2 ∥ T3 (página y tarjeta en archivos distintos) | `flutter test` en verde; pantalla a 390 px igual al mockup |

---

### Task 1: Cierres OP en widgets pequeños, sin cambio visual
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · refactor mecánico de presentación
**Qué entrega:** la pantalla Cierres OP se ve y funciona exactamente igual que hoy, pero la página y la tarjeta quedan partidas en widgets de un archivo cada uno: filtros, selector con búsqueda, vistas de error y vacío, diálogo de confirmación de auditado y diálogo de Notitarea. Se borra el archivo barril del módulo.
**Files:**
- Modify: `lib/presentation/modules/pcc/cierresOP/pages/cierre_op_page.dart`. Queda solo la composición. El estado de los filtros sigue en la página.
- Modify: `lib/presentation/modules/pcc/cierresOP/widgets/cierre_op_card.dart`. Los diálogos salen a sus propios archivos.
- Create, en `lib/presentation/modules/pcc/cierresOP/widgets/`:
  - `cierre_op_filtros.dart`: formulario de filtros con callbacks, sin estado propio.
  - `cierre_op_searchable_sheet.dart`: el `_SearchableBottomSheet` actual, hecho público.
  - `cierre_op_error_view.dart` y `cierre_op_empty_view.dart`: las vistas `_buildErrorView` y `_buildEmptyView` actuales.
  - `cierre_op_confirmar_auditado_dialog.dart` y `cierre_op_notitarea_dialog.dart`: los diálogos actuales, con los mismos textos y validaciones.
- Delete: `lib/presentation/modules/pcc/cierresOP/cierre_op_exports.dart`.
- Create: `test/presentation/pcc/cierres_op/cierre_op_filtros_test.dart`.

**Contrato:**
- Cada widget nuevo recibe datos y callbacks; ninguno llama a `sl` salvo donde hoy ya lo hace la tarjeta (las acciones).
- Textos, colores, tamaños y comportamiento idénticos a `origin/dev`.
- Se puede elegir otro nombre de archivo si es más claro, siempre en `snake_case` dentro de `widgets/`.

**Costura de prueba:** widget test de `cierre_op_filtros.dart`. Con los valores dados, muestra los seis filtros y «Consultar», y al tocar «Consultar» llama al callback. Sirve de red para T2.
**Verificación:**
- `flutter analyze` sobre `cierresOP/` sin issues y `flutter test` en verde.
- `git grep cierre_op_exports` vacío.
- Revisión manual de que la pantalla se ve igual que en `origin/dev`: filtros, tarjeta, error, vacío y los dos diálogos.
- [ ] Hecha · evidencia: código en `f9a11313` (page 1133→377, card 1007→836, 6 widgets nuevos, barril borrado). `cierre_op_filtros_test` 3/3 (rojo antes: el widget no existía); suite 13/13. `flutter analyze` sin warnings ni errores: los 47 infos de `withOpacity` vienen iguales de `origin/dev`. Revisores sin P0/P1. P2 anotados: closures redundantes, 17 parámetros en `CierreOpFiltros` y el controller de Notitarea sin `dispose`, todos heredados. **Falta la revisión manual en el dispositivo (R6).**

### Task 2: Página rediseñada: filtros, fechas, «Todas», plegado y estados
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla, con una regla pequeña (`**TODAS**`) cubierta por test
**Qué entrega:** la pantalla se titula «Cierres OP». Arranca con los filtros abiertos, Marca, Género, Tipo de prenda y Auditado en «Todas», y un texto de ayuda, sin consultar. «Fecha final» deja escoger hasta hoy + 1 año. Al consultar, los filtros se pliegan, aparece un icono de filtros en la barra superior y debajo se lee «N OP encontradas». La carga, el vacío y el error siguen el mockup, con «Volver a intentar» como hoy.
**Files:**
- Modify: `lib/presentation/modules/pcc/cierresOP/pages/cierre_op_page.dart`. Cambian el AppBar con el icono de filtros, el plegado, la línea del conteo, el estado inicial con la ayuda, las fechas por defecto, la opción «Todas» y la traducción a `**TODAS**`. Desaparece el aviso «Por favor completa todos los filtros».
- Modify, en `lib/presentation/modules/pcc/cierresOP/widgets/`:
  - `cierre_op_filtros.dart`: etiquetas «Fecha inicial» y «Fecha final», fechas máximas y «Todas» como opción fija.
  - `cierre_op_searchable_sheet.dart`: la opción fija «Todas».
  - `cierre_op_error_view.dart` y `cierre_op_empty_view.dart`: el aspecto del mockup.
  - `cierre_op_shimmer.dart`: el shimmer de la tarjeta A.
- Create, en `lib/presentation/modules/pcc/cierresOP/widgets/`:
  - `cierre_op_conteo.dart`: la línea «N OP encontradas».
  - `cierre_op_boton_filtros.dart`: el icono del AppBar.
- Modify, si hace falta para el plegado: `bloc/cierre_op_state.dart` y `bloc/cierre_op_event.dart`. El `formularioVisible` y el `ToggleFormularioEvent` actuales se reusan.
- Create: `test/presentation/pcc/cierres_op/cierre_op_consulta_test.dart`.

**Contrato:**
- **«Todas»:** en Marca, Género y Tipo de prenda, la opción visible es «Todas» y en la llamada se envía `**TODAS**` (D11). Auditado mantiene su mapeo actual.
- **Fechas:**
  - Por defecto, las de hoy: hoy − 30 → hoy.
  - «Fecha inicial» deja escoger hasta hoy.
  - «Fecha final» deja escoger hasta hoy + 1 año (D10).
- **Barra superior:** el icono de filtros solo aparece tras consultar. Usa `filter_alt`, y `filter_alt_off` en `AppColors.brand400` cuando los filtros están abiertos. No hay «Actualizar» (D13).
- **Conteo:** «N OP encontradas», en singular cuando es 1. Se ve con resultados o vacío, no con error.
- **Textos:** los del mockup (D13).

**Costura de prueba:**
- Widget test de la página con `CierreOpBloc` y `FiltrosBloc` simulados (mocktail).
  - Al tocar «Consultar» con todo en «Todas», el bloc recibe `ConsultarCierresEvent` con `**TODAS**` en marca, género y tipo de prenda.
  - Tras `CierreOpLoaded` con 14 cierres se ve «14 OP encontradas» y el icono de filtros.
- Test de los filtros: la fecha máxima de «Fecha final» es hoy + 1 año y la de «Fecha inicial» es hoy.

**Verificación:**
- `flutter test` en verde, con el test en rojo antes del cambio.
- `flutter analyze` sin issues.
- Contra dev con `API_ENVIRONMENT="local"`, nunca PROD: una consulta con todo en «Todas» responde 200 y el conteo coincide con legacy (CA3).
- Pantalla a 390 px igual al mockup.
- [ ] Hecha · evidencia: código en `d91a2c65`. Tests: `cierre_op_consulta_test` 5/5 y `cierre_op_filtros_test` 7/7 (rojo antes: «No matching calls», sin el conteo, sin el parámetro `hoy`). Mutación de `literalTodas` detectada (2 fallan). Suite 22/22. Analyze sin warnings: quedan 35 infos `withOpacity`, todos preexistentes. Revisores sin P0/P1. Desviaciones aceptadas contra el mockup: en error no hay icono de filtros (D13, el toggle solo existe en Loaded) y «Todas» se antepone en `CierreOpFiltros` en vez de en `searchable_sheet`. P2 anotados: el 29/02 da un día de más en D10, se perdió el `AnimatedContainer` de 300 ms, «sin filtro» tiene tres literales, `hoy` es solo para el test y faltan tests de CA1, CA5 y error. **Falta: CA3 contra dev (¿el SP acepta `**TODAS**`?) y la revisión a 390 px.**

### Task 3: Tarjeta variante A
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla
**Qué entrega:** cada OP se ve en la tarjeta de la variante A del mockup. Lleva la foto ancha con el margen encima, los costos destacados en formato «$ 18.450.000», Cerradas, Programadas y Cumplimiento en fila, y chips de #OP, fecha, proyecto, atraso y liquidación (estos dos solo si son > 0). La franja de acciones tiene «Auditar» y «Notitarea», que funcionan como hoy. Los datos son los mismos que muestra la tarjeta actual.
**Files:**
- Modify: `lib/presentation/modules/pcc/cierresOP/widgets/cierre_op_card.dart`, con la jerarquía nueva.
- Modify, solo el aspecto si el mockup lo pide: `widgets/cierre_op_confirmar_auditado_dialog.dart` y `widgets/cierre_op_notitarea_dialog.dart`.
- Create: `test/presentation/pcc/cierres_op/cierre_op_card_test.dart`.

**Contrato:**
- Los mismos campos de `CierreOpEntity` que pinta hoy la tarjeta (D9). Muestras no se agrega.
- Costos con `NumberFormat("'$ '#,##0", 'es_CO')`, como en PCC Op por Cerrar.
- Colores de margen, cumplimiento y atraso con los umbrales actuales.
- `_marcarAuditado` y `_crearNotitarea` conservan su lógica y sus llamadas.

**Costura de prueba:** widget test de la tarjeta con una `CierreOpEntity` de ejemplo.
- Con CostoCierre 18450000 se lee «$ 18.450.000».
- Sin foto se ve el marcador.
- Una OP auditada muestra «Auditado» deshabilitado.
- Los chips de atraso y liquidación no aparecen cuando son 0.

Para las acciones, `sl` se registra con dobles o el test se limita al render.
**Verificación:**
- `flutter test` en verde, con el test en rojo antes del cambio.
- `flutter analyze` sin issues.
- Revisión manual: auditar con confirmación y crear una Notitarea contra dev, nunca PROD.
- Tarjeta a 390 px igual al mockup.
- [ ] Hecha · evidencia: código en `345186df`. `cierre_op_card_test` 9/9: contra la card anterior falla 9/9 (re-ejecutado por la sesión), y la vieja además desbordaba 112 px a 390. Suite 31/31; analyze sin warnings. D9 verificado por el revisor: mismos campos y umbrales, y acciones sin líneas en el diff. La lista de la página quedó en 16/8/16/20 con separador 16 (coordinación con T2) y `ancho: 700` se quitó de los tests. Revisores sin P0; su P1 era el `git add -f`, resuelto. P2 anotados: con la foto en 404 el toque igual abre el diálogo, Cerradas y Programadas llevan ahora separador de miles (como el mockup), `Poppins` se repite y el test no cubre umbrales ni toques. **Falta: auditar y Notitarea contra dev, y la tarjeta a 390 px.**

---

### Task 4: Tarjeta con los campos de legacy y la foto vertical completa
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T3
**Ejecutor:** sonnet · pantalla
**Qué entrega:** la tarjeta de cada OP muestra los campos de legacy: Costo OP, Presu OP, Precio, Margen %, Programadas, Cerradas, Unid. Liquidación, Muestras, Días atraso (también negativos), Fecha cierre, Marca y Nombre ref. Todos se ven siempre. Proyecto y #OP van en letra pequeña bajo el nombre, y ya no aparecen Cumplimiento ni Código. La foto se ve vertical y completa a la izquierda, sin recorte. Las acciones siguen igual.
**Files:**
- Modify: `lib/presentation/modules/pcc/cierresOP/widgets/cierre_op_card.dart`.
- Modify: `test/presentation/pcc/cierres_op/cierre_op_card_test.dart`.

**Contrato:**
- D15 y D16 prevalecen sobre el mockup en la tarjeta. Margen, costos, franja de acciones y formato «$ 18.450.000» siguen como en T3.
- Días atraso se pinta tal como llega (−5 → «−5»). Mantiene el color actual para > 30. Para ≤ 0 lleva un color neutro: ni rojo ni ámbar.
- Muestras sale de `CierreOpEntity`. Si la entidad no lo trae, se agrega al modelo y a la entidad desde el JSON que ya devuelve el API, sin tocar ConnectionAPI.
- La foto es 3:4 con `BoxFit.contain` o equivalente, sin recorte. Tocarla sigue ampliándola.
- `_marcarAuditado` y `_crearNotitarea` sin cambios.

**Costura de prueba:** widget test de la tarjeta a 390.
- Con DiasAtraso −5 se lee «−5».
- Con Muestras 0 y Liquidación 0 se ven los dos.
- No aparecen «Cumplimiento» ni el código.
- Se ven Proyecto y #OP.
- La imagen usa un ajuste sin recorte.
- No hay overflow.

**Verificación:**
- `flutter test` en verde, con los tests nuevos en rojo antes del cambio.
- `flutter analyze` sin warnings.
- Tarjeta a 390 px con una foto vertical real, revisada por el arquitecto.
- [ ] Hecha · evidencia: código en `6f1101d0`. `cierre_op_card_test` 15/15: contra la card de T3 falla 11/15 (re-ejecutado por la sesión). Suite 37/37; analyze sin warnings. Revisores sin P0/P1. P2 anotados: con la foto en 404 el toque igual abre el diálogo (heredado de T3), se usa «-5» con guion ASCII y no con «−», el test de ceros es frágil, quedan getters muertos en la entidad (`tieneAtraso`, `porcentajeCumplimiento`) y «Unid. Liquidación» puede encogerse. **Falta: la tarjeta a 390 px con una foto vertical real.**

---

### Task 5: Permisos COP1 y COP2 desde el token
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T4
**Ejecutor:** opus · permisos
**Qué entrega:** el filtro «Auditado» y el botón «Auditar» solo aparecen para quien tiene el permiso `COP1`, y «Notitarea» solo para quien tiene `COP2`. Los permisos se leen de la sesión, como en el resto de módulos. Sin el permiso, el control no se muestra y Auditado no filtra, es decir, se envía como «Todas».
**Files:**
- Modify: `lib/presentation/modules/pcc/cierresOP/pages/cierre_op_page.dart`, que hoy tiene el permiso del filtro fijo en `true`.
- Modify: `lib/presentation/modules/pcc/cierresOP/widgets/cierre_op_card.dart`, que hoy tiene los permisos de los botones fijos en `true`.
- Create o Modify: los tests de página y tarjeta en `test/presentation/pcc/cierres_op/`.

**Contrato:**
- Se lee el usuario de `SessionCubit` y se busca el submódulo `OP_CRR` en cualquier módulo, como `requisiciones_page.dart`. Así no depende del código del módulo padre, que viene de la BD y no está en ningún repo.
- La consulta del permiso queda en un solo lugar, la página, y la tarjeta recibe los booleanos. Así se puede probar sin sesión.
- Sin cambios en ConnectionAPI ni en el login.

**Costura de prueba:** widget tests con los permisos inyectados.
- Sin `COP1` no se ve «Auditado» en los filtros ni «Auditar» en la tarjeta.
- Sin `COP2` no se ve «Notitarea».
- Con los permisos, se ven.
- Sin `COP1`, la consulta manda Auditado sin filtrar.

**Verificación:**
- `flutter test` en verde, con los tests en rojo antes del cambio.
- `flutter analyze` sin warnings.
- En la app local, con un usuario con permisos y otro sin ellos, después de OPS-SR-003-1.
- [ ] Hecha · evidencia: código en `e5ecbcff`. `COP1`/`COP2` se leen con `context.watch<SessionCubit>()` buscando `OP_CRR` en cualquier módulo: el código del módulo padre no está en ningún repo, así que no se usó `PermissionHelper` con un código fijo. `SessionCubit` se provee en `lib/app.dart:25`. Tests: de página y tarjeta con los permisos inyectados, y `cierre_op_permisos_sesion_test` con un usuario real en la sesión, incluido un cambio de sesión (rojo antes: «Found 0 widgets»). Suite 47/47. Revisores: los P1 de leer por contexto, el `try/catch` y el test de la ruta real quedaron corregidos. **Falta: OPS-SR-003-1 y la prueba con un usuario con permisos y otro sin ellos.**

### Task 6: Notitarea con el parámetro correcto y respaldo DIRPRODUC1
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T5
**Ejecutor:** sonnet · corrección de integración acotada
**Qué entrega:** al crear una Notitarea, la app pide el parámetro `UsuarioAsignaTareaCierreOP` por la ruta que expone el API y asigna la tarea a ese usuario, o a `DIRPRODUC1` si el parámetro viene vacío, como en legacy. Muestra el aviso de éxito o de error.
**Files:**
- Modify: `lib/data/api_services/pcc/cierre_op_acciones_api_service.dart`, en `obtenerParametro`.
- Modify: `lib/presentation/modules/pcc/cierresOP/widgets/cierre_op_card.dart`, en `_crearNotitarea`: el respaldo y que los avisos usen un context montado.
- Create: `test/data/pcc/cierre_op_acciones_api_service_test.dart` o similar.

**Contrato:**
- `GET api/Utils/parametro?nombreParametro=UsuarioAsignaTareaCierreOP` → `{parametro, valor}`. Se verifica contra `UtilsController` de ConnectionAPI, que no se toca.
- `valor` vacío o nulo → `DIRPRODUC1`.
- Título, fecha a + 3 días y payload de Taskmania sin cambios.

**Costura de prueba:** test del servicio con `DioClient` simulado: arma la query y devuelve `valor`. Y un test del respaldo: con `valor` vacío, se usa `DIRPRODUC1`.
**Verificación:**
- `flutter test` en verde, con los tests en rojo antes del cambio.
- En la app local contra dev, crear una Notitarea y ver la tarea creada en Taskmania con el usuario correcto.
- [ ] Hecha · evidencia: código en `8303b753`. `GET /Utils/parametro?nombreParametro=` lee `valor`. `resolverUsuarioNotitarea` cae a `DIRPRODUC1` si el valor viene vacío o el API responde 404 o 409 (un parámetro inexistente da 409 por `QueryFirstAsync` y el middleware). Red, 401 y 500 muestran el aviso de error. Los avisos usan el context montado de la tarjeta. Tests del servicio: contra el servicio anterior fallan 3/3 (re-ejecutado por la sesión). 7 casos del resolvedor. Suite 59/59. Revisores: el P1 de probar la composición quedó corregido. **Falta: crear una Notitarea contra dev y verla en Taskmania.**

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-SR-003-1 | Confirmar que `COP1` y `COP2` existen bajo `OP_CRR` en el catálogo de permisos de MobileBaguer y asignarlos a quienes auditan o crean Notitareas (D17) | arquitecta | antes |

## Riesgos residuales

- **Conflicto con SR-002 en `cierre_op_page.dart`:** SR-002 cambia el selector privado por el compartido, que no está en `dev`. Como T1 saca ese selector a su propio archivo, el que se integre segundo resuelve el conflicto. Si SR-002 entra primero, SR-003 puede adoptar el selector compartido al rebasar.
- **`**TODAS**` en marca, género y tipo de prenda:** se pasa crudo a `APP_SRCierresOP`. No está verificado contra la BD que el SP lo acepte en esos parámetros (legacy lo hace así). Se confirma con CA3.
- **Deuda de la spec §8:** COP1/COP2, la ruta del parámetro de Notitarea, la validación desde ≤ hasta, las acciones fuera de capas y el literal en el cliente. Ninguna se toca aquí.
- **Sin pruebas previas del módulo:** la red de T1 es un test de los filtros más la revisión manual. Una regresión visual fina puede pasar.
