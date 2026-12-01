# Auditoría PVP-001 — PVP: filtrar por estado y buscar en el listado de recepciones

> Auditor: Claude Code / Opus 5.5 (subagente `auditor`, contexto limpio) · Fecha: 2026-12-01
> Implementó: Claude Code / orquestador de `/implementar` con ejecutores (T1 opus, T2–T3 sonnet) · HEAD: `fe215cb7`
> Panel: R1 funcional, R2 bugs, R3 calidad (módulo compartido de PVP, diff de ~2.500 líneas), R6 fidelidad de interfaz (parcial, ver abajo), R7 seguridad (entra por el campo de búsqueda) · Contraste: `spec.md` + `plan.md` + mockup `docs/mockups/PVP-001-filtro-busqueda-recepciones.html` · Fidelidad de interfaz: **NO VERIFICADA en la lista → `/qa`** (carga y error sí, en emulador)
> R4 y R5 no se lanzan: sin SQL, sin dinero, sin escrituras nuevas, sin auth.
> Base auditada:
> - `worktrees/PVP-001/flutter/MobileBaguer` (`feature/PVP-001` @ `fe215cb7` vs `origin/dev` @ `580257e5`; la base no recibió cambios desde que se implementó)

## Veredicto: APPROVED

**NO VERIFICADO: fidelidad de interfaz de la lista (fila de búsqueda, sheet, chip, contador, sin resultados) en un teléfono real; pasa a `/qa`.** El usuario con sesión en el emulador no tiene rol de PVP en el ERP de pruebas (`apierptest`), así que la bandeja responde error y la lista no se puede levantar.

La implementación cumple los 7 resultados de spec §2 y los 11 criterios de §3 a nivel de bloc y de widget a 390 px. La regla de grupos conserva el tono de cada badge (mismo orden de subcadenas que `origin/dev`), la búsqueda normaliza tildes y mayúsculas, las cantidades del sheet cuentan toda la bandeja y D13 está bien aplicado: refrescar y cambiar de rol limpian, la acción no. No hay llamadas nuevas al ERP. Re-ejecuté los tests: 88/88 de PVP y 414 + 1 rojo preexistente en la suite completa. No hay P0, P1 ni P2. Quedan 3 P3 de documentación y de capas.

## Hallazgos

### P3 — Evidencia del plan: los archivos del REQ sí aparecen en la lista de `estilos_test`

**Archivos:**
- `docs/requirements/PVP-001/plan.md:94` (evidencia de T3)
- `docs/requirements/PVP-001/corte.md:12`

**Qué pasa:** La evidencia de T3 dice «ninguno de los archivos de este REQ está en la lista» del test rojo. La salida real de `test/architecture/estilos_test.dart` lista `pvp_factura_card.dart` (5), `pvp_feedback_view.dart` (3) y `pvp_ui.dart` (9), los tres tocados por el REQ. Comparé `TextStyle(` en `origin/dev` y en HEAD: 5→5, 3→3, 9→9. Los archivos nuevos tienen 0.

**Impacto real:** No hay regresión: el rojo ya estaba en la base, porque los archivos de `pvp/` no están en `linea_base.dart`. La frase del corte («ningún archivo de este REQ subió su conteo») es la correcta. La del plan es inexacta.

**Fix sugerido:** Corregir la frase del plan para que diga «están en la lista con el mismo conteo que en la base».

---

### P3 — El bloc depende de `widgets/pvp_ui.dart` por el grupo de estado

**Archivos:**
- `lib/presentation/modules/producto/pvp/bloc/pvp_event.dart:4`
- `lib/presentation/modules/producto/pvp/bloc/pvp_state.dart:6`
- `lib/presentation/modules/producto/pvp/widgets/pvp_ui.dart:9-24`, `:97-115`

**Qué pasa:** `PvpGrupoEstado` y `PvpUi.grupoEstado` (regla de dominio) viven en el archivo de estilos de widgets, y el evento y el estado del bloc lo importan. `capas_test` pasa porque es presentación contra presentación. El implementador ya lo anotó como P2 de T3.

**Impacto real:** Ninguno en runtime. Solo acopla el bloc a un archivo de UI.

**Fix sugerido:** Mover el enum y `grupoEstado` a `utils/` (junto a `pvp_busqueda.dart`) y dejar `tonoGrupo` en `PvpUi`. No urge.

---

### P3 — Las notas del mockup contradicen D13

**Archivos:**
- `docs/mockups/PVP-001-filtro-busqueda-recepciones.html:84`
- `docs/requirements/PVP-001/spec.md` §5 D13

**Qué pasa:** El mockup dice «Al recargar la bandeja (refrescar, volver de una acción o cambiar de rol) el filtro y el texto se borran». D13, posterior, establece que después de una acción se mantienen. El código sigue a D13, que es lo correcto.

**Impacto real:** Un lector de `/qa` que use el mockup como guion podría esperar el comportamiento viejo.

**Fix sugerido:** Que `/qa` tome D13 y el criterio 9 de la spec, no la nota del mockup. Si se edita el mockup, quitar «volver de una acción».

## Verificaciones ejecutadas

- Revisión estática del diff `origin/dev...HEAD` (14 archivos, +2.499 / −54):
  - `bloc/pvp_bloc.dart`: reinicio en `PvpBandejaSolicitada`, `PvpBandejaRefrescada` y `PvpRolCambiado` solo si el rol cambia (línea 67). `_onAccionSolicitada` no toca texto ni filtro (D13).
  - `bloc/pvp_state.dart`: `facturasVisibles` (condición Y), `conteoPorGrupo` sobre `facturas` sin texto ni filtro, `sinGrupo` excluido del conteo y visible solo sin filtro (D12).
  - `widgets/pvp_ui.dart`: `grupoEstado` repite el orden exacto de `tonoEstado` de `origin/dev`, y `tonoGrupo` asigna los mismos tonos. `PvpEstadoBadge` y `PvpEstadoFiltros` siguen llamando a `tonoEstado`, sin regresión de color.
  - `utils/pvp_busqueda.dart`: normalización por runas. La guarda de largo de `_TextoResaltado._rango` evita índices corridos con caracteres que cambian de largo al pasar a minúsculas.
  - `pages/pvp_page.dart`: `CustomScrollView` con cabecera fija, que solo se pinta con `facturas` no vacía y en `success` (criterio 10). Mantiene `LiquidPullToRefresh` y `AlwaysScrollableScrollPhysics`. El resumen sigue recibiendo `state.facturas` completa.
  - `widgets/pvp_busqueda_filtro_row.dart`: el controlador se sincroniza con el bloc en `didUpdateWidget`, así que refrescar o limpiar vacía el campo. La altura de la cabecera y la de la fila salen de una sola función.
  - Fidelidad contra el mockup (código contra HTML): textos («Buscar proveedor, descripción o factura», «Mostrando:», «Sin resultados», los 3 mensajes, «Limpiar búsqueda y filtro», «Filtrar por estado»), orden y etiquetas de los 6 grupos, tonos, «N de M» (12 px, neutral400, cifras tabulares), icono `filter_alt_off` y `search_off`, renglones del sheet de 52 px, punto de filtro activo, resaltado brand400 al 22 %. Todo coincide.
- R7: el texto del buscador no sale del dispositivo, no se interpola en HTML, SQL ni URL, y solo se pinta con `Text` o `TextSpan`. Sin hallazgos.
- Validación sintáctica: `flutter analyze lib/presentation/modules/producto/pvp test/presentation/producto/pvp` → 2 avisos, ambos en `pvp_resumen_header.dart` (no tocado por el REQ, `PREEXISTENTE`). Cero en los archivos del REQ.
- Pruebas:
  - `flutter test test/presentation/producto/pvp/`
  - `flutter test` (suite completa)
- Tests nuevos versionados: `git ls-files test/presentation/producto/pvp` lista los 4 (`git add -f` aplicado).
- Validación contra BD real: no aplicó (sin SQL). `.env` del worktree con `API_ENVIRONMENT="dev"`. ERP de pruebas `apierptest.todocuotas.com`. Nada contra PROD.
- R6 en dispositivo: `flutter build apk --debug --flavor empresa` de HEAD `fe215cb7`, instalado con `adb install -r` en `emulator-5554` (Android 17, 1440×3120), con la sesión existente. Navegué a Módulos → PVP.

## Resultado de pruebas

- PVP: **88/88 en verde** (re-ejecutado por el auditor).
- Suite completa: **414 verde + 1 rojo** (`test/architecture/estilos_test.dart`, `PREEXISTENTE`: 24 archivos sin línea base, entre ellos 3 del REQ con conteo igual a `origin/dev`).
- Cobertura de criterios de spec §3 por test: 1 (bloc y widget «2 de 8»), 2 y 3 (búsqueda y bloc «PACIFICO»), 4 («Aprobada» + «nike»), 5 (0 en «En gestión»), 6 (cantidades sin cambio con texto), 7 («Anulada» solo con Todos), 8 (refrescar y rol, en bloc y widget), 9 (acción exitosa y fallida conservan, en bloc), 10 (carga, error y vacía sin fila), 11 (sin resultados y limpiar). Escalado de texto 1,5 sin overflow en fila, chip y sheet.
- Dispositivo: con el estado de carga y con el de error **no se pinta la fila de búsqueda** (criterio 10, parcial). Capturas en `auditoria-capturas/r6-dispositivo-cargando.png` y `auditoria-capturas/r6-dispositivo-error.png`.

## Limitaciones de verificación

- **R6, NO VERIFICADO en teléfono:** el usuario con sesión en el emulador no tiene rol de PVP en el ERP de pruebas («El usuario no coordina ningún tipo de prenda ni tiene permiso de Gerencia o del Equipo Importación»). Pantallas y casos que pasan a `/qa`, con un usuario de Gerencia o Importación y una bandeja con datos, a 390 px de ancho lógico:
  1. Lista sin filtro: fila fija con el buscador y el icono, y la fila se queda pegada al bajar (mockup, pestaña 1).
  2. Sheet de estados: «Todos» y 6 renglones con cantidad, incluidos los 0. Se cierra al tocar (pestaña 2, criterios 5 y 6).
  3. Filtro «Aprobada»: icono verde con punto, chip «Mostrando: Aprobada ✕» y «N de M» (pestaña 3, criterio 1).
  4. Filtro + texto, y resaltado en factura y proveedor (pestaña 4, criterios 2, 3 y 4).
  5. Sin resultados y «Limpiar búsqueda y filtro» (pestaña 5, criterio 11).
  6. Bandeja vacía sin fila (pestaña 8).
  7. Teclado: foco del campo, la «x», el botón «buscar» del teclado y que la lista no salte al escribir.
  8. Pull-to-refresh y cambio de rol con filtro activo: todo vuelve a cero (criterio 8).
  9. Aprobar una referencia y volver: filtro y texto siguen (criterio 9, D13).
  10. Texto grande del sistema (1,3 o más): la fila no se corta y el sheet se lee.
  11. Badges del listado y del detalle con el mismo color que en `dev`.
- El emulador quedó con la app de `feature/PVP-001` instalada (debug) en lugar del build que tenía. La sesión se conservó.

## Riesgos residuales

1. Los grupos salen de subcadenas del texto libre del ERP: un estado nuevo sin palabra clave solo se ve con «Todos» (deuda documentada en spec §8).
2. `PvpFacturaCard` se desborda 33 px a 390 px con rol gerencia y «Pendiente de aprobación» (`PREEXISTENTE`, fuera del alcance, candidato a `/fix`). En `/qa` se va a ver en las mismas pantallas de este REQ; no es regresión del REQ.
3. `estilos_test` sigue rojo en `dev` mientras `linea_base.dart` no incluya `pvp/`.

Siguiente: `/qa PVP-001` en sesión nueva.

---

# Correcciones post-auditoría

> Completar esta sección solo cuando se ejecute `/post-auditoria`.

---

# Re-auditoría final

> Completar esta sección solo cuando se ejecute `/re-auditoria`.
