# Auditoría SR-002 — Producto: migrar la consulta de PCC Op por Cerrar a Flutter

> Auditor: Claude Code (subagente auditor, contexto limpio) / claude-opus-5-5 · Fecha: 2026-11-09
> Implementó: Claude Code / sesión orquestadora de `/implementar` con ejecutores · HEAD: ConnectionAPI `91637d0`, MobileBaguer `297b684f`
> Panel: R1, R2, R3, R5, R6, R7 (en serie por el consolidador; el prefactor de T1 lo revisó un subagente aparte, sin conocer mis conclusiones) · Contraste: `spec.md` + `plan.md` + `docs/mockups/SR-002-pcc-op-por-cerrar.html` · Fidelidad de interfaz: **NO VERIFICADA → /qa**
> Base auditada:
> - `worktrees/SR-002/flutter/ConnectionAPI` (`feature/SR-002` vs `bf5c25c` = `origin/dev`)
> - `worktrees/SR-002/flutter/MobileBaguer` (`feature/SR-002` vs `6fd67051` = `feature/SR-001`; diff propio `6fd67051..297b684f`)

## Veredicto: CHANGES_REQUESTED

**NO VERIFICADO:** la pantalla en dispositivo (R6), los SP con `sp_helptext`, los requests contra dev y la comparación con legacy. Todo esto pasa a `/qa` con la lista de §Limitaciones. **Tren:** la base no recibió cambios desde la implementación. `origin/dev` de ConnectionAPI sigue en `bf5c25c` y `feature/SR-001` de MobileBaguer sigue en `6fd67051`. Ojo: `origin/dev` de MobileBaguer **ya apunta a `6fd67051`** (reflog: «update by push»), así que SR-001 y el `biometry: true` ya están en `dev` de MobileBaguer (ver Riesgos).

El código cubre los siete resultados de la spec §2. Compila, `flutter test` pasa 50/50 y `flutter analyze` no da errores ni advertencias en lo tocado. El prefactor de T1 no cambia nada visible en Cierres OP ni en PCC Corte. Un criterio de aceptación literal no se cumple: CA7 pide que «Costo OP» muestre «$ 18.450.000» y la tarjeta muestra «18.450.000 $». Lo reproduje con una prueba. Es una cifra que ve el usuario en cada tarjeta, así que es P1.

## Hallazgos

### P1 — Tarjeta OP: los costos salen con el «$» detrás («18.450.000 $») y no como pide CA7 («$ 18.450.000»)

**Archivos:**
- `worktrees/SR-002/flutter/MobileBaguer/lib/presentation/modules/producto/pcc_op_por_cerrar/widgets/pcc_op_card.dart:18-22` (formateador), `:68` y `:75` (Costo OP y Presu OP)
- `docs/proyectos/SR-pcc-showroom/requirements/SR-002/spec.md` §3 CA7 y §5 D14
- `docs/mockups/SR-002-pcc-op-por-cerrar.html:93` (`'$ '+n.toLocaleString('es-CO')`)

**Qué pasa:** `NumberFormat.currency(locale: 'es_CO', symbol: '$', decimalDigits: 0)` aplica el patrón de moneda de `es_CO` de `intl` ^0.20.2, que pone el símbolo después del número.

**Qué lo dispara (rúbrica):**
1. Un widget test del auditor, fuera del repo, en `C:\Users\ADMIN\AppData\Local\Temp\claude\cef3505e68e55d07\9e39f1f4-53d1-432a-b2f9-b0de0a61a9da\scratchpad\auditest\ca7_card_test.dart`. Pinta `PccOpCard` con `costoCierre: 18450000` y los textos que salen son `18.450.000\u00A0$` y `17.900.000\u00A0$`. El resto de la tarjeta está bien: «Sin foto», «15/10/2026», «1.250», y no aparece el código.
2. Está en el universo del REQ: pasa en todas las tarjetas de la pestaña OP, en las dos etiquetas de costo.
3. Frecuencia: siempre. No hay mitigación. Se recupera con un cambio de una línea.

Cierres OP usa el mismo formateador (`pcc/cierresOP/widgets/cierre_op_card.dart:384`): ese comportamiento es `PREEXISTENTE` allá y queda fuera de este REQ.

**Impacto real:** CA7 no se cumple, la cifra difiere del mockup aprobado (R6: texto o cifra = P1) y el formato es distinto al de legacy, que pone el «$» delante. Ningún test cubre la tarjeta. Por eso el error pasó la revisión de T2.

**Fix esperado:** el «$» delante con un espacio y separador de miles de es_CO, sin decimales. Por ejemplo, `NumberFormat.currency(locale: 'es_CO', customPattern: '\u00A4\u00A0#,##0', symbol: '\$', decimalDigits: 0)`, o `'\$ ' + NumberFormat.decimalPattern('es_CO').format(valor.round())`. Agregar un widget test de `PccOpCard` (con `-f`) que fije «$ 18.450.000» y el marcador «Sin foto» de CA7. Primero debe fallar.

---

### P2 — Hoja de selección: con «Todas» visible y sin coincidencias en la lista, se ven a la vez «Todas» y «No se encontraron resultados»

**Archivos:**
- `worktrees/SR-002/flutter/MobileBaguer/lib/presentation/modules/producto/shared/widgets/searchable_bottom_sheet.dart:192-215`
- `docs/mockups/SR-002-pcc-op-por-cerrar.html:187-188`: en el mockup, «Todas» cuenta como una opción más y el vacío solo sale cuando no queda ninguna

**Qué pasa:** la opción fija se pinta fuera de `_filteredItems`. El vacío se decide solo con `_filteredItems.isEmpty`. Si el buscador tiene «tod», o si las opciones no cargaron (lista vacía), se ve «Todas» arriba y debajo el icono `search_off` con «No se encontraron resultados». Solo aplica con `fixedOption`, así que Cierres OP no se afecta. Lo encontró el subagente de T1 y lo confirmé en el código.

**Impacto real:** es una diferencia de layout con el mockup y el mensaje contradice lo que está en pantalla. No cambia el dato consultado.

**Fix esperado:** mostrar el vacío solo cuando no haya ni opción fija visible ni ítems filtrados. Agregar un caso al test del bottom sheet.

---

### P3 — Anexo (sin round-trip)

- `pcc_op_por_cerrar_page.dart:133,142,153`: usa `PccCorteErrorView` y `PccCorteEmptyView` desde otro submódulo. Funciona, pero el nombre no es genérico. Ya estaba anotado en T2.
- `pcc_op_filtros.dart:412-437`: la línea «No se pudieron cargar las opciones de los filtros.» con «Reintentar» no está en el mockup. Se acepta por resiliencia (decisión anotada en T2). Es `GAP DE SPEC` menor.
- `ConnectionAPI/Domain/Entities/Producto/PccOpPorCerrarResumenEntity.cs:12`: `Id` no se usa. Si el SP no lo devuelve, Dapper lo deja vacío sin fallar.
- `ConnectionAPI/API/Controllers/ProductoController.cs:769`: `string marca = null` es coherente con el proyecto API, que no tiene `Nullable` activado (el build da CS8632 en los `string?` de la l.227). No se cambia.
- `searchable_bottom_sheet.dart:115,253,260`: hay `withOpacity` deprecado, heredado al mover la clase privada de Cierres OP. Analyze lo marca como info.
- Deuda ya anotada en el plan: duplicación con `pcc_corte` (pestañas, shimmer, SnackBar), la copia del bottom sheet en `surtido_page.dart` y la falta del test del handler (ConnectionAPI no tiene harness).

## Verificaciones ejecutadas

- **Revisión estática focalizada en:**
  - ConnectionAPI, el diff completo (`bf5c25c..91637d0`, 9 archivos, +243): controller, query, validador, handler, DTO, entidades y repositorio Dapper. Comparé con `ValidationBehavior`, que lanza `BadRequestException`, y con `ExceptionHandlingMiddleware`, que la convierte en 400 con el detalle.
  - MobileBaguer: capas data y domain, bloc y estado, página, filtros, selector, tarjeta, barra, tabla, ruta, DI, `modules_service` y `api_urls`.
  - Prefactor T1 (`d56793db`): un subagente lo comparó línea a línea contra `_SearchableBottomSheet` en `6fd67051`. Resultado: sin `fixedOption` no hay ninguna diferencia visible en Cierres OP, y PCC Corte conserva «Error al cargar proyectos» y «No hay proyectos en corte».
- **R1 funcional:** los siete bullets de §2 tienen código. Cobertura por criterio de aceptación:
  - CA2: bloc test con reloj; `FechaSelector` con `lastDate` igual a hoy por defecto (`fecha_selector.dart:42`).
  - CA5, CA6, CA8 y CA9: bloc tests.
  - CA7: falla (P1).
  - CA1, CA3, CA4 y CA10: dependen de BD, dev o dispositivo (NO VERIFICADO). Por código, CA4 se cumple: el cliente omite el parámetro (`pcc_op_por_cerrar_api_service.dart:28-30`) y el repositorio pone `**TODAS**` (`ProductoRepository.cs` `FiltroOTodas`). CA10 también: `[Authorize]` en `ProductoController.cs:762`.
- **R2 bugs:**
  - No hay llamada concurrente mientras carga.
  - Reintentar repite los filtros de la última consulta.
  - El 29/02 cae en el 28/02.
  - `fechaCierre` acepta nulo en el modelo y en el backend.
  - Las opciones «TODAS» del servidor se filtran (`opcionesSinTodas`).
  - Los filtros viajan en `queryParameters` de Dio, que los codifica. Legacy no los codificaba.
- **R5 BD:** sin SQL escrito. Hay dos llamadas `CommandType.StoredProcedure` con parámetros Dapper (`fechaDesde`, `fechaHasta`, `marca`, `genero`, `tipoPrenda`). **No se ejecutó ninguna query**, porque el agente no tiene acceso a datos.
- **R7 seguridad:**
  - El endpoint tiene `[Authorize]`.
  - Los filtros van como parámetros del SP, no concatenados, así que no hay inyección.
  - No hay secretos en el diff.
  - No hay IDOR: la consulta no depende del usuario.
  - El backend no valida el permiso `PCC_OPC`. Es deuda aceptada en D13 y no es hallazgo.
- **R6 interfaz:** solo comparación estática contra el mockup.
  - Coinciden los textos: «PCC Op por Cerrar», «Fecha inicial», «Fecha final», «Marca», «Género», «Tipo de prenda», «Consultar», «N OP encontrada(s)», «Filtros»/«Ocultar», «OP»/«Resumen», «No hay OP por cerrar», «Error al cargar las OP», el texto del estado inicial y el aviso de fechas.
  - Coinciden las medidas: foto de 220 px, columnas de 84/flex/76/44 y filas alternadas.
  - Difieren la moneda (P1) y la hoja con vacío (P2).
  - Sin capturas.
- **Validación sintáctica:**
  - `dotnet build MobileBaguerAPI.sln` (ConnectionAPI): **0 errores**, 640 advertencias preexistentes.
  - `flutter analyze` sobre lo tocado: **0 errores y 0 advertencias**. Solo infos de `withOpacity` heredadas.
- **Pruebas ejecutadas:**
  - `flutter test` (MobileBaguer, suite completa): **50/50 en verde**.
  - Widget test del auditor, fuera del repo (`scratchpad/auditest/ca7_card_test.dart`): **falla CA7**. El caso del modelo (fecha nula y números como texto) pasa.
- **Validación contra BD real:** no aplicó. No hay acceso a datos, por instrucción.

## Resultado de pruebas

- `flutter test`: 50 pasan, 0 fallan.
- `dotnet build`: 0 errores.
- Prueba del auditor sobre `PccOpCard`: «Costo OP» = `18.450.000 $`, cuando se esperaba `$ 18.450.000`.
- El worktree quedó limpio (`git status` vacío): la prueba del auditor vive fuera del repo.

## Limitaciones de verificación

Pendientes para `/qa` o para el arquitecto. Ninguno está verificado.

1. **OPS-SR-002-2, `sp_helptext` de `APP_SRCerrarOP` y `APP_SRCerrarOPResumen`:**
   - Los nombres exactos de los parámetros. El código envía `@fechaDesde`, `@fechaHasta`, `@marca`, `@genero` y `@tipoPrenda`. Si el SP usa otros nombres, **todas** las llamadas dan 500 y la pantalla queda en error. El SP hermano `APP_SRCierresOP` usa `@desde`, `@hasta` y `@Marca`, así que no sirve de precedente.
   - Si los parámetros son `varchar` o `date`.
   - Las columnas y sus tipos: costos `double` o `decimal`, si `FechaCierre` acepta nulo y si existe `Id` en el resumen.
   - Qué fecha filtra el rango.
   - Si `Foto` es una URL absoluta.
2. **Requests contra ConnectionAPI dev:**
   - `GET api/producto/pcc-op-por-cerrar?desde=2026-10-01&hasta=2026-10-31` debe dar 200 con `items` y `resumen` (CA3).
   - `…&marca=Baguer` debe coincidir con legacy filtrando por Baguer (CA4).
   - `desde=2026-11-15&hasta=2026-11-10` debe dar 400.
   - Sin token debe dar 401 (CA10).
3. **Comparar con legacy** `ShowRoom/InformePCC` con el mismo rango y filtros: el conteo de OP (riesgo de que NHibernate colapse filas con el mismo `Codigo`) y las filas del RESUMEN (CA3).
4. **OPS-SR-002-1:** dar de alta `PCC_OPC` y asignarlo. Con eso se verifica CA1 (visible con la asignación, oculto sin ella).
5. **R6 en dispositivo a 390 px, junto al mockup.** Pantallas y estados a revisar:
   - Inicial.
   - Cargando, con el shimmer y el bloque de foto.
   - Con datos en la pestaña OP: tarjeta con foto, tarjeta sin foto y el formato de costos ya corregido.
   - Con datos en la pestaña Resumen.
   - Vacío.
   - Error con «Reintentar».
   - Fechas al revés, con el SnackBar.
   - La hoja de Marca, Género y Tipo de prenda con buscador y «Todas».
   - Barra plegada con «Filtros»/«Ocultar».
   - Cierres OP, para confirmar que el prefactor de T1 no cambió nada.
   - Además: en una pantalla baja (unos 640 px de alto) o con texto agrandado, revisar que filtros, barra y pestañas, que no se desplazan, no dejen sin espacio la lista ni desborden.

## Riesgos residuales

1. **Parámetros de los SP sin confirmar.** Es el riesgo mayor: si no coinciden, el endpoint falla siempre. Se cierra con el punto 1 de Limitaciones antes del deploy de ConnectionAPI.
2. **SR-001 ya está en `dev` de MobileBaguer.** `origin/dev` es `6fd67051` por push directo, y eso incluye `biometry: true` fijo en `lib/data/auth/repositories/auth.dart:56`, que es `PREEXISTENTE` para SR-002. El plan decía que esa rama estaba «sin push» y la regla del tren pide un solo PR por tren. El arquitecto debe decidir si revierte `biometry: true` en `dev` antes de cualquier build desde esa rama.
3. **Conteos distintos a legacy** si NHibernate colapsa filas con el mismo `Codigo`. Si pasa, se decide en un REQ hijo.
4. **`Foto` relativa:** si lo es, todas las tarjetas mostrarían «Sin foto» (el `errorWidget` lo absorbe sin romper nada).
5. La imagen de `PCC_OPC` es provisional (la misma de `PCC_COR`). ConnectionAPI no tiene pruebas automáticas del handler.

## Siguientes acciones

- `/post-auditoria SR-002`: corregir el P1 de formato de moneda con un test de `PccOpCard`. Recomiendo además el P2 de la hoja (es un cambio local con test); el arquitecto decide si entra.
- Arquitecto: cerrar los puntos 1 a 4 de Limitaciones y revisar el riesgo 2 (`biometry: true` en `dev`).

---

# Correcciones post-auditoría

> Completar esta sección solo cuando se ejecute `/post-auditoria`.

---

## Post-auditoría · 2026-11-09

| Hallazgo | Cambio | Archivo(s) | Evidencia |
|---|---|---|---|
| P1 formato de costos | `NumberFormat("'$ '#,##0", 'es_CO')` | `pcc_op_card.dart`, `pcc_op_card_test.dart` | `8d660159`; rojo, verde y mutación; 53/53 |
| P2 y P3 | No se corrigen: no son gate y el arquitecto no los marcó | — | — |

---

# Re-auditoría final

> Completar esta sección solo cuando se ejecute `/re-auditoria`.

## Re-auditoría 1 (final) · 2026-11-09

> Auditor: Claude Code (subagente auditor, contexto limpio) / claude-opus-5-5
> Diff auditado: MobileBaguer `297b684f..8d660159` (`origin/feature/SR-002` = `8d660159`). ConnectionAPI sin cambios (HEAD `91637d0`).

### Veredicto: APPROVED

El P1 está resuelto. La corrección toca solo el formateador de costos de `PccOpCard` y agrega su test. No hay regresiones ni scope creep. No queda ningún P0 ni P1 abierto. Los SP, dev, legacy y la pantalla siguen **NO VERIFICADOS** por instrucción del arquitecto y pasan a `/qa`.

### Hallazgo → evidencia

| Hallazgo | Estado | Evidencia |
|---|---|---|
| P1 · costos «18.450.000 $» (CA7) | **Resuelto** | `pcc_op_card.dart:19`: `NumberFormat("'\$ '#,##0", 'es_CO')`, usado en `:65` (Costo OP) y `:72` (Presu OP). El nuevo `pcc_op_card_test.dart` fija `$ 18.450.000` y `$ 17.900.000`, `$ 0` y `-$ 5.000`. **Rojo re-ejecutado por el auditor:** copié ese test sobre `297b684f` en un worktree temporal y los 3 casos fallan («Found 0 widgets with text "$ 18.450.000"»). Después borré ese worktree. **Verde:** en `8d660159`, `flutter test` da 53/53. El test está versionado (`git ls-files`, porque `test/` está en `.gitignore`). |
| P2 · «Todas» y vacío a la vez | Abierto, no gate | El arquitecto no lo marcó. Queda como residual para `/qa` o para un fix. |
| P3 (anexo) | Abiertos, no gate | Sin cambios. |

### Regresiones y alcance

- El diff tiene 2 archivos, +55 −5: el formateador (una línea y un comentario) y el test nuevo. No toca `_miles`, `_fecha`, Cierres OP (`cierre_op_card.dart` sigue con su formateador, `PREEXISTENTE`) ni ConnectionAPI. No hay scope creep.
- `flutter analyze` sobre los 2 archivos tocados: «No issues found!».
- El patrón `#,##0` redondea a entero, como pedía la spec (sin decimales). Con negativos el signo va delante (`-$ 5.000`). Ningún criterio de aceptación pide otra cosa.
- El worktree auditado queda limpio (`git status` vacío).

### Residuales (no reabren)

- **P3 nuevo:** el fix esperado pedía que el test de `PccOpCard` fijara también el marcador «Sin foto» de CA7. El test nuevo usa `foto: ''` pero no lo comprueba. En la ronda 1, el test del auditor sí vio «Sin foto». Es cobertura, no un defecto.
- El P2 y los P3 de la ronda 1, sin cambios.

### Pendiente del arquitecto y de `/qa` (sigue NO VERIFICADO)

Siguen abiertos los puntos 1 a 5 de §Limitaciones de la ronda 1: el `sp_helptext` de `APP_SRCerrarOP` y `APP_SRCerrarOPResumen` (OPS-SR-002-2), los requests contra dev (200, 400 y 401), la comparación de conteos con legacy, el alta de `PCC_OPC` (OPS-SR-002-1) y la revisión R6 en dispositivo a 390 px, que ahora incluye ver «$ 18.450.000» en pantalla. También sigue abierto el riesgo 2: `biometry: true` ya está en `dev` de MobileBaguer.

Siguiente: `/qa SR-002` en sesión nueva.
