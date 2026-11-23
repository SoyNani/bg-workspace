# Auditoría AC-001-1 — Logs de inactivación: filtrar por estado de gestión

> Auditor: Claude Code / Opus 5.5 (subagente `auditor`, contexto limpio) · Fecha: 2026-11-18
> Implementó: Claude Code / Opus 5.5 (orquestador) con ejecutor sonnet · HEAD: `bbf83e7e`
> Panel: R1, R2 (REQ hijo, sobre el diff) + R6 por mockup aprobado · R5 no aplica (sin SQL) · R7 no aplica (el diff no agrega entrada de usuario, auth ni SQL: el estado es una opción cerrada sobre datos ya cargados) · Contraste: `spec.md` + `plan.md` T1 + spec del padre `AC-001/spec.md` + mockup `docs/mockups/AC-001-1-filtro-estado-gestion.html` variante A · Fidelidad de interfaz: **NO VERIFICADA → /qa**
> Sesgo declarado: el auditor es el mismo modelo que implementó, en otra sesión y sin heredar su conversación.
> Base auditada:
> - `worktrees/AC-001-1/flutter/MobileBaguer` (`feature/AC-001-1` @ `bbf83e7e` vs `origin/feature/AC-001` @ `47240103`)

## Veredicto: APPROVED

**R6 NO VERIFICADO:** no hubo sesión para levantar la app, así que no hay captura a 390 px frente a la variante A. La parte visual no se cierra aquí y pasa a `/qa` con la lista de §Limitaciones. Tren: `git fetch` de la base al auditar; `origin/feature/AC-001` sigue en `47240103`, la base no recibió cambios desde que se implementó este REQ.

El diff cumple los tres bullets agregados y el bullet modificado de la spec, y los criterios 1 a 10 se sostienen en el código y en los tests, que re-ejecuté. La clasificación (`trim` + mayúsculas, nulo o vacío como Sin gestión, otro valor solo en Todos) está en un solo punto y la usan por igual la lista, el contador y los conteos de la hoja. No hay P0 ni P1. Quedan dos P2 de calidad (accesibilidad del botón y cobertura del criterio 8) y P3 menores.

## Hallazgos

### P2 — El ícono de filtro no se anuncia como botón ni como deshabilitado

**Archivos:**
- `lib/presentation/modules/rh/activacion_contratos/pages/act_con_logs_page.dart:470-475`
- `docs/requirements/AC-001-1/spec.md` §3 criterio 9

**Qué pasa:** `_FiltroEstadoButton` es `Opacity` + `Tooltip` + `GestureDetector`. El lector de pantalla lee «Filtrar por estado», pero no dice que es un botón ni que está deshabilitado mientras carga, sin registros o con error; el «apagado» del criterio 9 solo se ve.

**Impacto real:** visual correcto y tocable. Afecta solo a quien usa TalkBack o VoiceOver. Mismo patrón que `_RefreshButton` (`PREEXISTENTE` en el padre), por eso no sube.

**Fix esperado:** envolver en `Semantics(button: true, enabled: habilitado, ...)` o pasar a `IconButton`/`InkWell` con `onPressed: null` cuando no está habilitado.

---

### P2 — El criterio 8 se prueba con la misma lista y sin «Hasta»

**Archivos:**
- `test/presentation/activacion_contratos/act_con_logs_page_test.dart:551-588`
- `docs/requirements/AC-001-1/spec.md` §3 criterio 8

**Qué pasa:** los dos tests de recarga devuelven otra vez `siete`, la misma lista. No prueban que APP se aplique a «los registros nuevos», y Hasta no tiene test propio. Por lectura el código es correcto: `_cargar` asigna `_todos` y llama `_aplicarFiltro` con `_estado` (`act_con_logs_page.dart:89-91`), y Hasta pasa por el mismo `_cargar` (`:150-161`).

**Impacto real:** ninguno hoy. Un cambio futuro que olvide reaplicar el estado sobre la lista nueva no lo detectaría este test.

**Fix esperado:** en el test de fecha, devolver en la segunda consulta una lista distinta (por ejemplo, dos APP y un ERP) y comprobar «2 de 3 registros».

---

### P3 — Menores (anexo, sin round-trip)

- `widgets/act_con_estado_gestion_sheet.dart:6-30`: la regla de clasificación (`EstadoGestionFiltro.incluye`) vive en el archivo del widget de la hoja y la página la importa de ahí. Funciona; si otra pantalla la necesita, conviene moverla junto a la entidad.
- `widgets/act_con_estado_gestion_sheet.dart:13`: el campo `clave` existe solo para las `Key` de los tests.
- `widgets/act_con_estado_gestion_sheet.dart:21`: el `if (this == todos) return true;` repite la rama `todos => true` del `switch`.
- `pages/act_con_logs_page.dart:132`: `_estado` se asigna fuera de `setState`; no falla porque `_aplicarFiltro` llama `setState` en la línea siguiente.
- `withOpacity` deprecado: 7 usos nuevos (4 en `act_con_logs_page.dart`, 3 en la hoja). Es el patrón del módulo (`act_con_historial_page.dart` tiene 32); migrar a `withValues` en bloque, no en este REQ.
- `test/.../act_con_logs_page_test.dart:505`: el criterio 6 se prueba con «ZULUAGA» y no con «CEDI», porque los registros de ejemplo son todos de CEDI MEDELLÍN. La semántica probada es la misma (ERP + búsqueda sin coincidencias → «0 de 7 registros» y «Sin resultados», conteos sin cambio).

## Verificaciones ejecutadas

- Tren: `git fetch origin` en el worktree; `origin/feature/AC-001` = `47240103` = `merge-base` de `feature/AC-001-1`. `origin/feature/AC-001-1` = `bbf83e7e` (pusheada). Worktree limpio salvo `pubspec.lock` (de `pub get`, sin commitear, fuera del diff).
- Revisión estática del diff completo (`git diff origin/feature/AC-001...feature/AC-001-1`, 3 archivos, +623/−57):
  - `act_con_logs_page.dart`: `_estado`, `_aplicarFiltro` (estado Y búsqueda), `_filtroHabilitado`, `_abrirFiltroEstado` (conteos sobre `_todos`, null al cerrar sin elegir), `_buildBuscador`, `hasFiltro` del vacío, `_FiltroEstadoButton`.
  - `act_con_estado_gestion_sheet.dart`: enum, normalización, hoja y opción.
  - Test nuevo: 14 casos sobre 7 registros (nulo, «», «  », «ERP», « erp », «APP», «G»).
- R1, criterio por criterio (spec §3):
  1. Arranca en `todos`, ícono `info200` sin punto (`:49`, `:251`). Test «abre en Todos».
  2. Orden fijo por `EstadoGestionFiltro.values`, conteos 7/3/2/1, Todos con `radio_button_checked`. Test de orden y conteo.
  3. Elegir cierra la hoja (`pop(estado)`), filtra, punto y `brand400`. Test ERP.
  4. Nulo, vacío y espacios son Sin gestión; « erp » cuenta como ERP. Tests.
  5. «G» solo en Todos. Test.
  6. Contador con estado y búsqueda; «Sin resultados» por `hasFiltro` (`:336-338`); conteos sin búsqueda. Test (con «ZULUAGA», ver P3).
  7. Cerrar fuera devuelve null y no cambia `_estado` (`:131`). Test.
  8. Desde y ↻ recargan y conservan APP. Ver P2.
  9. Deshabilitado si carga, error o vacío (`:118-119`, `:475`). Tres tests.
  10. Elegir no llama al caso de uso. Test con `verify(...).called(1)`.
  - Bullet modificado del padre: el contador aplica búsqueda y estado. Registrado en `AC-001/spec.md` §10.
  - Alcance: solo la vista de Logs; sin cambios en `ConnectionAPI` ni SQL. Cero scope creep.
- R2: sin carreras nuevas (el ícono está deshabilitado mientras `_isLoading`, así que la hoja no puede abrirse con una carga en vuelo y `_todos` no cambia con la hoja abierta); `!mounted` cubierto tras el `await`; filtro activo + recarga vacía muestra «Sin registros en este periodo» y no «Sin resultados» (`hasFiltro` exige `_todos.isNotEmpty`); filtro activo + error muestra el error y reintentar reaplica el estado.
- R6 estático (sin captura): tokens y medidas contra el CSS del mockup A: `brand400` = `#A1FF0A`, `info200` = `#55A4F8`, `darkSecondary` = `#1B2B3A`; botón 50 px, radio 12, fondo y borde activo 0.12/0.45, punto 8 px en top 9/right 10, opacidad 0.35 deshabilitado; hoja con radio 20, padding 10/24, asa 40×4, título 16/600, opción 14/20 con radio 22, etiqueta 15 (600 marcada) y conteo 13/0.5. Coinciden. El mockup también pinta el punto con el ícono apagado, igual que el código.
- Validación contra BD real: no aplicó (sin SQL; el filtro trabaja sobre lo cargado).

## Resultado de pruebas

- `flutter test test/presentation/activacion_contratos/`: **40/40 en verde** (re-ejecutado por el auditor).
- `flutter test` (suite completa): **276/276 en verde** (re-ejecutado por el auditor, 1 min 41 s).
- `flutter analyze` sobre `lib/presentation/modules/rh/activacion_contratos` y `test/presentation/activacion_contratos`: **0 errores**. 3 warnings, todos en archivos fuera del diff (`act_con_bloc.dart:177`, `act_con_contrato_card.dart:25`, `PREEXISTENTE`). En los archivos del diff solo hay infos `deprecated_member_use` por `withOpacity`: 7 nuevos (4 en la página, que pasa de 20 a 24, y 3 en la hoja), el mismo patrón que usa todo el módulo (ver P3).
- Los tests usan `GetLogInactivacionesUseCase` simulado con `mocktail`; no tocan red ni BD. No se corrió nada contra PROD.

## Limitaciones de verificación

- **R6, NO VERIFICADO → `/qa`.** Capturas a 390 px de la rama `feature/AC-001-1`, frente a la variante A del mockup, en «Logs de inactivación»:
  1. Lista con datos y filtro en Todos: ícono azul, sin punto, a la derecha del buscador y a la misma altura.
  2. Hoja «Estado de gestión» abierta: asa, título, Todos / Sin gestión / ERP / APP con radio y conteo a la derecha, Todos marcado en verde lima, fondo oscurecido.
  3. ERP elegido: ícono verde lima con punto, contador «{n} de {total} registros», solo tarjetas ERP.
  4. ERP + búsqueda sin coincidencias: «0 de {total} registros» y «Sin resultados».
  5. Cargando, sin registros en el periodo y con error: ícono apagado que no abre la hoja.
  6. Revisar el glifo: el código usa `Icons.filter_list` (Material Icons) y el mockup Material Symbols Rounded; diferencia de trazo posible.
- Literales reales de `estadoGestion` en `APP_GetLogInactivacionesByFecha`: sin confirmar (spec §6). En `/qa`, con datos de dev, comprobar que Sin gestión + ERP + APP sumen Todos o explicar la diferencia.

## Riesgos residuales

1. Si el SP devuelve otro texto para ERP o APP (por ejemplo «G»), esos registros solo se verán en Todos y la hoja mostrará ERP o APP en 0 (spec §6, aceptado en D3).
2. Con un filtro activo, una recarga vacía deja el ícono apagado con el punto verde; el usuario no puede volver a Todos hasta que haya registros. Coincide con el mockup y con D5.
