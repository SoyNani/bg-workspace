# Plan · PVP-001 · PVP: filtrar por estado y buscar en el listado de recepciones

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/PVP-001-filtro-busqueda-recepciones.html` · **Aprobado:** 2026-12-01
> **Linaje:** `feature/PVP-001` nace de `dev` por repo: `flutter/MobileBaguer` → `origin/dev`. No se mergea `feature/rutero-produccion-ajustes`: ya está en `dev` (D1). Tren: —.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** ninguna
> **Reparto:** una persona

## Restricciones

- Sin cambios en el servicio del ERP: la bandeja se sigue pidiendo igual (GET `ComprasRecepcionApp/bandeja` con `usuario`, `rol`, `idCompra`). Filtro y búsqueda trabajan sobre `state.facturas` (D2).
- No regresión: cada `PvpEstadoBadge` y `PvpEstadoFiltros` (chips de referencias del detalle) conserva su color actual; `PvpFacturaPage` no cambia.
- La tarjeta `PvpFacturaCard` no agrega la descripción (D11); solo resalta el texto buscado en factura y proveedor.
- Pull-to-refresh, `PvpRolSelector`, `PvpResumenHeader`, carga, error y bandeja vacía se calcan de `origin/dev`; el resumen no cambia con el filtro (D12).
- Limpieza: `PvpBandejaSolicitada`, `PvpBandejaRefrescada` y `PvpRolCambiado` (cuando el rol sí cambia) reinician filtro y texto; `PvpAccionSolicitada` no los toca (D13).
- Tests nuevos bajo `test/` se versionan con `git add -f` (`.gitignore` ignora `/test/`, trampa de `AGENTS.md` del repo).

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «Sobre la lista de recepciones hay una fila fija con el campo «Buscar proveedor, descripción o factura» y, a su derecha, el icono de filtro.» | T2 (fila y campo), T3 (icono) |
| «Al escribir, la lista muestra solo las recepciones cuyo proveedor, descripción o factura contienen el texto, sin distinguir mayúsculas ni tildes. La «x» del campo borra el texto.» | T1 (normalización), T2 |
| «El icono de filtro abre un sheet con «Todos» y los 6 estados: Costo pendiente, Rechazada o devuelta, Pendiente de aprobación, Aprobada completa, Aprobada y En gestión o borrador. Cada estado muestra su cantidad de recepciones, aunque sea 0.» | T1 (grupos), T3 |
| «Al tocar un estado, el sheet se cierra y la lista muestra solo las recepciones de ese estado. «Todos» quita el filtro. Con un filtro activo, el icono se ve marcado.» | T3 |
| «Con filtro o búsqueda activos aparecen el chip «Mostrando: {estado} ✕», que quita el filtro, y el contador «N de M» junto al título «Recepciones».» | T2 (contador), T3 (chip) |
| «Si el filtro y la búsqueda no dejan ninguna recepción, la pantalla lo dice y ofrece «Limpiar búsqueda y filtro».» | T2 (mensaje y limpiar texto), T3 (limpiar también el filtro) |
| «Al refrescar la bandeja o cambiar de rol, el filtro y el texto vuelven a cero. Después de aprobar o rechazar una recepción se mantienen (D13).» | T2 (texto), T3 (filtro) |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | Tests unitarios de grupo y normalización en verde; badges con el mismo color |
| 2 | T2 | — | Bloc test y widget test de búsqueda en verde; pantalla vista en teléfono |
| 3 | T3 | — | Bloc test y widget test de filtro en verde; criterios §3 de la spec recorridos en teléfono |

---

### Task 1: Grupo de estado y búsqueda sin tildes
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** opus · regla de dominio con casos borde (orden de subcadenas)
**Qué entrega:** La app sabe a qué grupo pertenece cada estado de recepción (Costo pendiente, Rechazada o devuelta, Pendiente de aprobación, Aprobada completa, Aprobada, En gestión o borrador, o sin grupo) y el color del badge sale de ese grupo, así que se ve igual que hoy. Además puede comparar textos sin mayúsculas ni tildes, base de la búsqueda.
**Files:**
- Modify: `lib/presentation/modules/producto/pvp/widgets/pvp_ui.dart` — tipo `PvpGrupoEstado` (6 grupos + `sinGrupo`) con su etiqueta visible; función de grupo desde `estadoNombre`; `tonoEstado` pasa a derivar del grupo.
- Create: `lib/presentation/modules/producto/pvp/utils/pvp_busqueda.dart` — normalización (minúsculas, sin tildes ni diéresis, `ñ` → `n`, espacios recortados) y la regla de coincidencia de una recepción con un texto (D4).
- Create: `test/presentation/producto/pvp/pvp_ui_test.dart`, `test/presentation/producto/pvp/pvp_busqueda_test.dart`.
**Contrato:**
- Grupo, mismo orden que hoy `tonoEstado` (sin cambiar el resultado): contiene `costo` → Costo pendiente; `rechaz` o `devuel` → Rechazada o devuelta; `aprobaci` o `espera` → Pendiente de aprobación; `aprob` y `complet` → Aprobada completa; `aprob` → Aprobada; `borrador` o `gesti` → En gestión o borrador; resto o nulo → sin grupo (tono neutro).
- Coincidencia: el texto normalizado y no vacío está contenido en `nombreProveedor`, `descripcion` o `factura` normalizados; texto vacío coincide con todo.
- No se importan helpers de otros módulos (`taskmania`, `cedi`): la normalización vive en PVP.
**Costura de prueba:** tests unitarios puros sobre la función de grupo y la coincidencia.
**Verificación:** `flutter test test/presentation/producto/pvp/` en verde. Casos mínimos: «Pendiente de aprobación» → Pendiente de aprobación; «Aprobada completa» → Aprobada completa; «Aprobada» → Aprobada; «Devuelta» → Rechazada o devuelta; «En gestión» → En gestión o borrador; «Anulada» y nulo → sin grupo; para cada grupo, `tonoEstado` devuelve el mismo tono que en `origin/dev`. «NIKE» coincide con «Tenis Nike Court Vision hombre»; «pacifico» con «Importadora Pacífico S.A.S.»; «fe-184» con «FE-18452».
- [x] Hecha · evidencia: `fb799215`; `flutter test test/presentation/producto/pvp/` 28/28 en verde (re-ejecutado por la sesión); `flutter analyze` sin avisos en los archivos tocados; revisión en dos ejes sin P0/P1.
  - Decisiones: `grupoEstado` compara con `toLowerCase` sin quitar tildes, igual que `origin/dev`; `PvpGrupoEstado.sinGrupo` lleva la etiqueta «Sin grupo», que no se muestra; T3 la excluye del sheet.
  - P2 anotados: el mapa de tildes ya está duplicado en 5 módulos sin utilidad compartida (costumbre del repo); `pendienteAprobacion(String?)` y el grupo homónimo no son equivalentes («Aprobación de costo»); el test de etiquetas usa `take(6)`; sin NFD ni `ã õ ç`.

### Task 2: Buscar recepciones
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla
**Qué entrega:** Sobre la lista de recepciones hay un campo fijo «Buscar proveedor, descripción o factura» que filtra mientras se escribe, resalta el texto en factura y proveedor y muestra el contador «N de M». Si no queda ninguna, aparece el mensaje de sin resultados con «Limpiar búsqueda y filtro». Al refrescar o cambiar de rol el texto se borra; después de aprobar o rechazar se mantiene.
**Files:**
- Modify: `lib/presentation/modules/producto/pvp/bloc/pvp_event.dart` — evento de cambio de texto y evento de limpiar búsqueda y filtro.
- Modify: `lib/presentation/modules/producto/pvp/bloc/pvp_state.dart` — campo `textoBusqueda`; getter de recepciones visibles; `copyWith` con el patrón de anulables del archivo.
- Modify: `lib/presentation/modules/producto/pvp/bloc/pvp_bloc.dart` — manejar los eventos nuevos; reiniciar el texto en `PvpBandejaSolicitada`, `PvpBandejaRefrescada` y `PvpRolCambiado` efectivo; no en `PvpAccionSolicitada`.
- Modify: `lib/presentation/modules/producto/pvp/pages/pvp_page.dart` — la fila de búsqueda queda fija sobre la lista; el selector de rol y el resumen siguen desplazándose; el pull-to-refresh se mantiene; contador «N de M» junto a «Recepciones» solo con filtro o búsqueda activos; estado sin resultados. La fila no se pinta en carga, error ni bandeja vacía.
- Create: `lib/presentation/modules/producto/pvp/widgets/pvp_busqueda_filtro_row.dart` — fila con el campo y su «x» (T3 le agrega el icono).
- Modify: `lib/presentation/modules/producto/pvp/widgets/pvp_factura_card.dart` — parámetro opcional del texto a resaltar en factura y proveedor; sin texto, se ve igual que hoy.
- Modify: `lib/presentation/modules/producto/pvp/widgets/pvp_feedback_view.dart` — icono del botón de acción configurable, por defecto el de recargar.
- Create: `test/presentation/producto/pvp/pvp_bloc_test.dart`, `test/presentation/producto/pvp/pvp_page_test.dart`.
**Contrato:** reglas de T1 (coincidencia). Mockup aprobado, pestañas 1, 4, 5, 6, 7 y 8. Sin llamadas nuevas al ERP.
**Costura de prueba:** `bloc_test` sobre `PvpBloc` con el repositorio simulado (patrón `test/presentation/producto/en_espera/en_espera_bloc_test.dart`); widget test de `PvpPage` con un bloc simulado (patrón `test/presentation/cartera/pbx_view_test.dart`).
**Verificación:** bloc test: escribir «nike» deja 2 de 8; `PvpBandejaRefrescada` y `PvpRolCambiado` dejan el texto vacío; `PvpAccionSolicitada` exitosa lo conserva. Widget test: con texto aparece «N de M» y, sin coincidencias, «Limpiar búsqueda y filtro» devuelve la lista; con la bandeja vacía no se pinta la fila. `flutter test` completo en verde y la pantalla vista en un teléfono.
- [x] Hecha · evidencia: `8cbf60e9`; `flutter test test/presentation/producto/pvp` 51/51 (re-ejecutado por la sesión); suite completa 377 verde + 1 rojo que ya fallaba en la base (`test/architecture/estilos_test.dart`: los archivos de `pvp/` no están en `linea_base.dart`; la sesión comprobó que los conteos de `TextStyle(` no subieron: card 5→5, feedback 3→3, página y fila 0); revisión en dos ejes sin P0/P1. **Pendiente R6:** pantalla en teléfono (teclado, foco, pull-to-refresh, resaltado); solo hay widget tests a 390×844.
  - Decisiones: `CustomScrollView` con `SliverPersistentHeader` fijo de 64 px; `_PvpView` pasó a `PvpView` pública para probarla; el texto se reinicia al inicio de `PvpBandejaRefrescada`, aunque el refresco falle; los espacios solos no cuentan como búsqueda; el resaltado marca la primera coincidencia.
  - P2 anotados: marcar `PvpView` con `@visibleForTesting`; no hay test del refresco fallido; el rango del resaltado vive en la tarjeta y no en `pvp_busqueda.dart`; los fixtures están duplicados entre los dos tests; la altura fija del header (T3 la revisa con el chip); el filtrado normaliza en cada `build`.

### Task 3: Filtrar por estado
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1, T2
**Ejecutor:** sonnet · pantalla
**Qué entrega:** A la derecha del buscador hay un icono que abre un sheet con «Todos» y los 6 estados, cada uno con su cantidad sobre toda la bandeja, aunque sea 0. Al tocar un estado, el sheet se cierra, la lista muestra solo ese estado sumado a la búsqueda, el icono queda marcado y aparece el chip «Mostrando: {estado} ✕». Al refrescar o cambiar de rol el filtro se borra; después de una acción se mantiene.
**Files:**
- Modify: `lib/presentation/modules/producto/pvp/bloc/pvp_event.dart`, `pvp_state.dart`, `pvp_bloc.dart` — grupo elegido (nulo = Todos), conteo por grupo sobre la bandeja completa, el filtro se suma al texto, reinicio como en T2, el evento de limpiar de T2 también borra el filtro.
- Create: `lib/presentation/modules/producto/pvp/widgets/pvp_estado_sheet.dart` — sheet con «Todos» y los 6 grupos, tono de `PvpUi` y cantidad; selección única.
- Modify: `lib/presentation/modules/producto/pvp/widgets/pvp_busqueda_filtro_row.dart` — icono de filtro, marcado con filtro activo; chip «Mostrando» debajo.
- Modify: `test/presentation/producto/pvp/pvp_bloc_test.dart`, `test/presentation/producto/pvp/pvp_page_test.dart`.
**Contrato:** grupo de T1; una recepción sin grupo solo aparece con «Todos» (D12); las cantidades no cambian con el texto. Mockup aprobado, pestañas 2, 3, 4 y 5.
**Costura de prueba:** la misma de T2: `bloc_test` de `PvpBloc` y widget test de `PvpPage`.
**Verificación:** bloc test: elegir Aprobada deja 2 de 8; Aprobada + «nike» deja solo las aprobadas con «nike»; conteos con 0 en «En gestión o borrador»; un estado «Anulada» solo con Todos; refrescar y cambiar de rol limpian, la acción no. Widget test: el sheet muestra los 7 renglones con cantidades, al tocar uno se cierra, el icono marcado y el chip visibles; la «✕» del chip quita el filtro. `flutter test` completo en verde y los criterios 1 a 11 de spec §3 recorridos en un teléfono.
- [x] Hecha · evidencia: `fe215cb7`; `flutter test test/presentation/producto/pvp` 88/88 y suite completa 414 verde + 1 rojo, que ya fallaba en la base (`estilos_test`; `pvp_factura_card`, `pvp_feedback_view` y `pvp_ui` aparecen con el mismo conteo que en la base; los archivos nuevos tienen 0 `TextStyle(`), todo re-ejecutado por la sesión; revisión en dos ejes con 2 P1 aceptados y corregidos con test: altura de la cabecera con el escalado de texto acotado a 1,3 (test a 1,5x sin overflow) y todo el chip «Mostrando» como zona táctil. **Pendiente R6:** criterios 1 a 11 en un teléfono.
  - Decisiones: el sheet es `isScrollControlled` porque los 7 renglones no cabían en 9/16 de 844 px; el escalado de texto de la fila se acota a 1,3; `PvpView` sigue pública porque `PvpPage` la usa (sin `@visibleForTesting`).
  - P2 anotados: el bloc importa `widgets/pvp_ui.dart` por `PvpGrupoEstado` (podría vivir en `utils/`); la decoración de «seleccionado» está repetida entre el sheet, el chip y el botón; el sheet recibe una foto del estado al abrirse.
  - Fuera del plan, ya estaba en la base: `PvpFacturaCard` se desborda 33 px a 390 px de ancho con el rol gerencia y «Pendiente de aprobación», porque el badge no limita su ancho. Los tests usan «En espera» para ese grupo. Candidato a `/fix`.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| — | Sin tareas operativas: no hay SQL, credenciales ni cambios en el ERP | — | — |

## Riesgos residuales

- Los grupos salen de subcadenas del texto libre del ERP: un estado nuevo que no cae en ningún grupo solo se ve con «Todos» hasta ajustar la regla de T1.
- Con D13, si una acción cambia el estado de una recepción filtrada (p. ej. pasa de Pendiente de aprobación a Aprobada), esa recepción sale de la lista al volver; es el comportamiento esperado del filtro.
- El repo no tiene CI ni `analysis_options.yaml`: la verificación es local con `flutter test`.
