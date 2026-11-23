# Plan · AC-001-1 · Logs de inactivación: filtrar por estado de gestión

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/AC-001-1-filtro-estado-gestion.html` (variante A) · **Aprobado:** 2026-11-18
> **Linaje:** `feature/AC-001-1` nace de `feature/AC-001` por repo: `flutter/MobileBaguer` → `origin/feature/AC-001` (@ `47240103` al planear). Tren: —.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** AC-001 (se despliega con él o después, nunca antes)
> **Reparto:** una persona

## Restricciones

- Solo cambia la vista «Logs de inactivación». La tarjeta, las fechas, el buscador, el menú y el Historial quedan como están en `feature/AC-001`.
- `flutter/ConnectionAPI` no cambia y no hay SQL. El filtro trabaja sobre lo que ya está cargado y no consulta la API.
- Los tests existentes de `act_con_logs_page_test.dart` siguen en verde.
- Fuera de alcance, como en la spec: opciones dinámicas, selección múltiple y entrada en el glosario.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «A la derecha del buscador de «Logs de inactivación» hay un ícono de filtro que abre la hoja «Estado de gestión», con las opciones Todos, Sin gestión, ERP y APP y el número de registros de cada una.» | T1 |
| «El usuario elige un solo estado. La hoja se cierra y la lista muestra solo los registros de ese estado. Tocar fuera de la hoja la cierra sin cambiar el filtro.» | T1 |
| «Con un estado distinto de Todos, el ícono de filtro se ve verde lima con un punto.» | T1 |
| Modificado: «En la vista de Logs, el usuario cambia las fechas Desde y Hasta, recarga con ↻, busca por NIT, nombre, código o centro y filtra por estado de gestión sobre lo ya cargado. El contador «{n} de {total} registros» aplica la búsqueda y el estado a la vez.» | T1 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | `flutter test` completo en verde y `flutter analyze` sin errores nuevos |

---

### Task 1: Filtro por estado de gestión en «Logs de inactivación»
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · pantalla con filtro local
**Qué entrega:** A la derecha del buscador de «Logs de inactivación» hay un ícono que abre la hoja «Estado de gestión», con Todos, Sin gestión, ERP y APP y el número de registros de cada uno. Al elegir un estado, la lista se filtra junto con la búsqueda y el ícono queda verde lima con un punto. El filtro se mantiene al recargar, y el ícono se ve apagado mientras carga, sin registros o con error.
**Files:**
- Modify: `lib/presentation/modules/rh/activacion_contratos/pages/act_con_logs_page.dart`: guarda el estado elegido (Todos por defecto), agrega el ícono a la derecha del buscador y aplica el estado junto con la búsqueda en `_filtrados` y en el contador. El estado se mantiene al volver a cargar.
- Create: `lib/presentation/modules/rh/activacion_contratos/widgets/act_con_estado_gestion_sheet.dart`: hoja inferior «Estado de gestión», con una opción por estado, su conteo y la marca de selección; devuelve el estado elegido. Sigue el estilo oscuro de las otras hojas del módulo (`act_con_activacion_sheet.dart`).
- Modify: `test/presentation/activacion_contratos/act_con_logs_page_test.dart` (se agrega con `git add -f`).

**Contrato:**
- Las opciones son fijas y van en este orden: Todos, Sin gestión, ERP, APP (D3).
- Para clasificar, `estadoGestion` se normaliza con `trim` y mayúsculas. Si queda vacío o es nulo, cuenta como Sin gestión; «ERP» es ERP y «APP» es APP. Cualquier otro valor solo entra en Todos.
- Los conteos se calculan sobre `_todos`, sin aplicar la búsqueda (D4).
- La lista y el contador «{n} de {total} registros» aplican estado Y búsqueda; si no queda ningún registro, se muestra «Sin resultados» (D5).
- Elegir una opción cierra la hoja; cerrarla sin elegir no cambia el filtro.
- El ícono es `filter_list`, con tooltip «Filtrar por estado». Con un estado distinto de Todos va en `brand400` con un punto `brand400`; si no, en `info200`.
- El ícono se deshabilita mientras carga, si no hay registros y si hay error.
- Elegir un estado no llama a `GetLogInactivacionesUseCase`.

**Costura de prueba:** widget test de `ActConLogsPage` en `act_con_logs_page_test.dart`, con el `GetLogInactivacionesUseCase` simulado que ya usa ese archivo. Cubre los criterios 1 a 10 de la spec §3 con los 6 registros de ejemplo (3 sin gestión, de ellos uno con « » y otro nulo; 2 ERP, de ellos uno « erp »; 1 APP) más uno con «G»:
- conteos en la hoja;
- elegir ERP deja 2 tarjetas y «2 de 7 registros», y el ícono tiene punto;
- «G» solo aparece en Todos;
- ERP más la búsqueda «CEDI» da «Sin resultados» y los conteos no cambian;
- tocar fuera conserva el filtro;
- al cambiar la fecha se conserva APP;
- el ícono está deshabilitado en carga, vacío y error;
- el caso de uso se llama una sola vez al elegir un estado.

**Verificación:** `flutter test test/presentation/activacion_contratos/` en verde, suite completa `flutter test` en verde y `flutter analyze` sin errores nuevos. Captura a 390 px frente a la variante A del mockup: la hoja abierta y el ícono activo.
- [x] Hecha · evidencia: commit `bbf83e7e`; 14 tests nuevos en `act_con_logs_page_test.dart` (rojos antes de implementar, en verde después); `test/presentation/activacion_contratos/` 40/40, suite completa 276/276 y analyze sin errores ni warnings. Revisión sin P0/P1. P2 anotados: el enum con la regla vive en `widgets/` junto a la hoja; el `if todos` sobra en `incluye`; el campo `clave` existe solo para las `Key` de los tests; el botón repite el patrón de `_RefreshButton` y no tiene semántica de botón; `_estado` se asigna fuera de `setState`; el criterio 8 se prueba con Desde y ↻, no con Hasta, y con la misma lista; la búsqueda del test es «ZULUAGA», no «CEDI», porque todos los registros de ejemplo son de CEDI MEDELLÍN; con un filtro activo y una recarga vacía, el ícono queda apagado pero conserva el punto. Pendiente: R6, captura a 390 px frente al mockup A.

---

## Tasks OPS

Ninguna.

## Riesgos residuales

- No se confirmaron los literales de `estadoGestion` en el SP `APP_GetLogInactivacionesByFecha`. Si devuelve otro texto para ERP o APP, esos registros solo se verán en Todos (spec §6).
- `feature/AC-001` sigue recibiendo fixes. Si cambia la vista de Logs después de `47240103`, `/implementar` hace `git pull` de la base antes de empezar.
