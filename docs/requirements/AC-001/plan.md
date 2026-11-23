# Plan · AC-001 · Activación de contratos: agregar un menú con Historial y Logs de inactivación, y mostrar Logs solo a quien tenga ACT_LOG

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/AC-001-logs-inactivacion.html` (variante A) · **Aprobado:** 2026-11-17
> **Linaje:** `feature/AC-001` nace de `dev` por repo: `flutter/MobileBaguer` → `origin/dev`. Tren: —.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** ninguna (OPS-AC-001-1 solo para ver «Logs» en un dispositivo real)
> **Reparto:** una persona

## Restricciones

- El worktree sale de `origin/dev`. El clon local está en `feature/unificar-permisos`, 75 commits atrás y con cambios locales: no se toca.
- El Historial de Activaciones (`act_con_historial_page.dart`) no cambia: se copia su patrón, no se refactoriza.
- Gastos no se toca: el menú es un widget propio del módulo (D11).
- `flutter/ConnectionAPI` no cambia. Sin SQL (D8, D9).
- Excluido, igual que en la spec: pantalla de detalle, filtro por estado, validación en la API y colores por estado.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En Activación de Contratos, el ícono de reloj de la barra superior se cambia por un ícono ☰ que abre un menú desplegable sobre fondo borroso, igual que en Gastos.» | T2 |
| «Todo usuario con acceso a Activación de Contratos ve en ese menú la opción «Historial», que abre el Historial de Activaciones de hoy.» | T2 |
| «Solo el usuario que tiene asignado el submódulo `ACT_LOG` ve además la opción «Logs».» | T2 |
| ««Logs» abre la vista «Logs de inactivación» con los registros de los últimos 30 días, del más reciente al más antiguo.» | T1, T2 |
| «En la vista de Logs, el usuario cambia las fechas Desde y Hasta, recarga con ↻ y busca por NIT, nombre, código o centro sobre lo ya cargado, con el contador «{n} de {total} registros».» | T1 |
| «Cada registro se muestra como una tarjeta de solo lectura con nombre, NIT, estado de gestión y la lista de inactivado, jefe, código, centro de costos, nómina, ingreso y fin de contrato.» | T1 |
| «La vista de Logs muestra estados de carga, vacío («Sin registros en este periodo»), búsqueda sin resultados («Sin resultados») y error («No se pudo cargar» con «Reintentar»).» | T1 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | `flutter test test/data/activacion_contratos test/presentation/activacion_contratos` en verde |
| 2 | T2 | — | Suite completa `flutter test` en verde + `flutter analyze` sin errores nuevos |

---

### Task 1: Vista «Logs de inactivación» de punta a punta
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · pantalla y consumo de un endpoint de lectura
**Qué entrega:** La app consulta los logs de inactivación por rango de fechas y los muestra en la vista «Logs de inactivación». Abre con los últimos 30 días y tiene filtro Desde/Hasta, ↻, búsqueda local, contador, tarjetas de solo lectura y estados de carga, vacío, sin resultados y error.
**Files:**
- Create: `lib/domain/activacion_contratos/entities/log_inactivacion_entity.dart`: entidad con los 11 campos de la respuesta.
- Create: `lib/data/activacion_contratos/models/log_inactivacion_api_model.dart`: `fromJson` y conversión a la entidad. `estadoGestion`, `nombreJefe` y las fechas son nulables.
- Modify: `lib/data/activacion_contratos/datasources/act_con_api_service.dart`: agrega `Future<List<LogInactivacionApiModel>> getLogInactivaciones({required DateTime fechaDesde, required DateTime fechaHasta})`, con el mismo estilo de `getContratosGestionados` (string literal, `yyyy-MM-dd`, `ApiType.miApiPrincipal`).
- Modify: `lib/domain/activacion_contratos/repositories/act_con_repository_interface.dart` y `lib/data/activacion_contratos/repositories/act_con_repository.dart`: `Future<Either<Exception, List<LogInactivacionEntity>>> getLogInactivaciones({required DateTime fechaDesde, required DateTime fechaHasta})`.
- Create: `lib/domain/activacion_contratos/usecases/get_log_inactivaciones_usecase.dart`: `GetLogInactivacionesUseCase.call({required DateTime fechaDesde, required DateTime fechaHasta})`.
- Modify: `lib/core/di/service_locator.dart`: registra el usecase en el bloque «activacion de contratos» (~L3050) con `registerLazySingleton`.
- Create: `lib/presentation/modules/rh/activacion_contratos/pages/act_con_logs_page.dart`: `ActConLogsPage({DateTime? hoy})`, un StatefulWidget con estado propio que copia el patrón de `act_con_historial_page.dart` (chips de fecha, refresh, buscador, contador, vistas de error y vacío) y usa la tarjeta de D13.
- Create: `test/data/activacion_contratos/act_con_logs_api_service_test.dart` y `test/presentation/activacion_contratos/act_con_logs_page_test.dart`.

**Contrato:** `GET ContratosInactivos/log-inactivaciones?fechaDesde=yyyy-MM-dd&fechaHasta=yyyy-MM-dd` responde `[{ nit:int, codigo:int, nombres, nomina, centro:int, nombreCentro, fechaInactivo, fechaFinContratoReal, nombreJefe, fechaIngreso, estadoGestion }]`, ya ordenado del más reciente al más antiguo; la app no lo reordena. Reglas de la vista (spec §3, criterios 5 a 11): Desde por defecto = `hoy − 30 días` y Hasta = `hoy`, solo la fecha. Desde va de 2020 a Hasta; Hasta va de Desde a hoy. Cambiar una fecha o tocar ↻ vuelve a consultar. La búsqueda, sin distinguir mayúsculas, filtra sobre lo cargado por `nit`, `nombres`, `codigo`, `centro` o `nombreCentro`, sin llamar la API. El contador dice «{filtrados} de {total} registros». NIT con puntos de miles; `fechaInactivo` como `dd/MM/yyyy  HH:mm`; ingreso y fin de contrato como `dd/MM/yyyy`; centro como «{centro} - {nombreCentro}». La etiqueta de estado muestra el texto tal cual en `AppColors.info200` y se oculta si viene vacío o nulo. Tocar la tarjeta no hace nada. Error: «No se pudo cargar», el mensaje sin «Exception: » y «Reintentar» con las mismas fechas. Textos literales del mockup.
**Costura de prueba:** (1) Test del ApiService con `DioClient` simulado con mocktail, como en `test/data/producto/en_espera_api_service_test.dart`: verifica ruta, query `fechaDesde`/`fechaHasta` en `yyyy-MM-dd` y el parseo de nulos. (2) Widget test de `ActConLogsPage(hoy: DateTime(2026,11,17))` con el usecase simulado en `sl`, como en `en_espera_page_test.dart`: la consulta inicial va con 2026-10-18 a 2026-11-17; con 3 registros, «ROJAS» deja «1 de 3 registros» sin una segunda llamada; «ZULUAGA» muestra «Sin resultados»; lista vacía muestra «Sin registros en este periodo»; un error muestra «No se pudo cargar» y «Reintentar» repite la llamada; la tarjeta muestra «NIT 1.036.452.871» y «1203 - CEDI MEDELLÍN».
**Verificación:** `flutter test test/data/activacion_contratos test/presentation/activacion_contratos` en verde y `flutter analyze` sin errores nuevos en los archivos tocados.
- [x] Hecha · evidencia: commit `a3eb22f5`; 17/17 tests en verde y analyze sin errores (solo `withOpacity` deprecado, como en el módulo). Corregido tras la revisión: P1 de «Exception: » doble y P1 de respuesta vieja que sobrescribe; los 4 tests nuevos fallan con el código anterior. Decisiones: Desde = `DateTime(y, m, d−30)`; una fila nula de la tarjeta se omite; NIT buscable con puntos; sin pull-to-refresh. P2 anotados y sin corregir: literales de ruta y `_fmt` duplicado (costumbre del servicio), fecha ISO con `Z` mostrada sin pasar a hora local si el backend la manda así, sin test del picker de límites. Pendiente R6: captura real frente al mockup (no hay sesión para levantar la app).

### Task 2: Menú ☰ con Historial y Logs según ACT_LOG
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** opus · regla de permisos por submódulo
**Qué entrega:** En Activación de Contratos, el reloj de la barra se cambia por un ícono ☰ que abre un menú igual al de Gastos, con «Historial» para todos y «Logs» solo para quien tiene el submódulo `ACT_LOG`. Cada opción abre su vista, y ✕, tocar fuera o el botón atrás cierran el menú.
**Files:**
- Create: `lib/core/constants/act_con_permisos.dart`: constantes `ACT_CON` (módulo) y `ACT_LOG` (submódulo), en el estilo de `cierre_mes_permisos.dart`.
- Create: `lib/presentation/modules/rh/activacion_contratos/widgets/act_con_menu_widget.dart`: speed dial copiado de `gastos_menu_widget.dart` (overlay blur 5 con negro al 60 %, opciones arriba a la derecha, animación elástica). Recibe `isMenuOpen`, `onToggleMenu`, `onHistorialTap`, `onLogsTap` y `mostrarLogs`.
- Modify: `lib/presentation/modules/rh/activacion_contratos/pages/act_con_page.dart`: quita el `IconButton history_rounded`, agrega el ☰ `brand400` 26 con `AnimatedRotation` (menú y ✕) y `_isMenuOpen`, envuelve el body en un `Stack` con el menú encima y hace que el botón atrás cierre primero el menú, como en `gastos_page.dart`. Historial y Logs navegan con la misma transición deslizante de hoy.
- Create: `test/presentation/activacion_contratos/act_con_menu_permisos_test.dart`.

**Contrato:** visibilidad de Logs = `context.hasSubmoduleAccess(ACT_CON, ACT_LOG)`, que lee el `SessionCubit`. Sin sesión o sin el submódulo, Logs no aparece. Orden de las opciones: Historial (`history_rounded`) y luego Logs (`receipt_long_outlined`). Textos «Historial» y «Logs». Tooltips «Abrir menú» y «Cerrar menú». Al elegir una opción, el menú se cierra y navega. Historial abre `ActConHistorialPage` sin cambios y Logs abre `ActConLogsPage` de T1.
**Costura de prueba:** widget test de `ActConPage` con un `SessionCubit` simulado y `ActConBloc` simulado, siguiendo `test/presentation/pcc/cierre_op_permisos_sesion_test.dart`. Con un usuario con `ACT_CON` sin `ACT_LOG`, tocar ☰ muestra «Historial» y no «Logs». Con `ACT_LOG`, muestra las dos en ese orden. Tocar fuera cierra sin navegar. Tocar «Logs» empuja `ActConLogsPage`. Ya no existe el ícono `history_rounded` en la barra.
**Verificación:** suite completa `flutter test` en verde. `flutter analyze` sin errores nuevos. Pantalla vista en emulador o dispositivo con y sin `ACT_LOG` asignado; si OPS-AC-001-1 no está hecho, queda como verificación pendiente en `corte.md`.
- [x] Hecha · evidencia: commit `0b400e82`; suite completa `flutter test` 257/257 en verde y analyze sin errores. El test de permisos tiene 8 casos (sin sesión, sin ACT_LOG, con ACT_LOG, orden, tocar fuera, atrás con el menú abierto, navegar a Logs, sin reloj en la barra). El de atrás falla con `canPop: true`. Corregido tras la revisión: P1 de sangría engañosa del bloque envuelto (solo espacios, `git diff -w` vacío). Decisiones: `PopScope(canPop: !_isMenuOpen)` en vez del `WillPopScope` deprecado de Gastos; opciones en top 70/60 como Gastos. P2 anotados: `hasSubmoduleAccess` con `read` (costumbre del repo), sin bypass de superadmin, literales de animación copiados de Gastos. Pendiente: pantalla en dispositivo con y sin `ACT_LOG` (depende de OPS-AC-001-1).

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-AC-001-1 | Dar de alta el permiso `ACT_LOG` en el submódulo `ACT_CON` del módulo `RH` (hecho; antes decía submódulo) y asignarlo a los usuarios que verán los logs | arquitecto | antes |

## Riesgos residuales

- La API no valida `ACT_LOG` (D8): el endpoint responde a cualquier usuario autenticado.
- Los valores de `estadoGestion` no están documentados; se muestran tal como llegan (D12).
- Límite de 10 solicitudes cada 10 s por IP: cambiar las fechas rápido puede devolver un error; se muestra el estado de error con «Reintentar».

## Ajustes post-entrega

### 2026-11-17 · `ACT_LOG` es permiso, no submódulo
**Síntoma:** el arquitecto tiene `ACT_LOG` asignado y la opción «Logs» no aparece en el menú.
**Causa:** la sesión trae `RH → submódulo ACT_CON → permiso ACT_LOG`. El menú lo buscaba como `módulo ACT_CON → submódulo ACT_LOG` (`hasSubmoduleAccess`), que nunca existe. El test pasaba porque armaba la sesión con esa misma forma equivocada.
**Corrección:** `ActConPermisos` pasa a `modulo = 'RH'`, `submodulo = 'ACT_CON'`, `permisoLogs = 'ACT_LOG'`, y `act_con_page.dart` usa `context.hasSpecificPermission(...)`. El test del menú arma la sesión con la forma real de la API (permisos como objetos con `codigoPermiso`).
**Evidencia:** commit `d5146411` en `feature/AC-001`, pusheado. Con el test corregido y el código anterior, 2 de 8 fallan (Logs no aparece); con la corrección, 8/8. Suite completa 257/257, `flutter analyze` sin errores nuevos.
- [x] Hecho

### 2026-11-18 · Estado de gestión en Logs: «G» como Gestionado, nulo visible y tarjeta verde
**Pedido:** si `estadoGestion` es `"G"`, la tarjeta dice «Estado gestión: Gestionado» y va de otro color; si es nulo, también se muestra.
**Decidido con el arquitecto:** nulo se muestra literal («null»); el color de «G» es verde (`success400`).
**Cambio:** `pages/act_con_logs_page.dart` (`_LogCard`): la etiqueta junto al NIT pasa a una fila «Estado gestión: …» con el rótulo en negrita como las demás (incluye el ajuste de `_InfoRow` que el arquitecto tenía sin commitear: rótulo en negrita, sin ícono). «G» → «Gestionado» y barra lateral verde; nulo → «null»; vacío o solo espacios sigue oculto; cualquier otro valor, tal como llega y en azul. Se aparta de spec §3.9 (texto tal cual, siempre azul, nulo oculto) por decisión del arquitecto; la spec no se edita.
**Evidencia:** MobileBaguer `23f1d952` (solo local: el push falla con «Repository not found», también desde el worktree de PBX-001; acceso de esta máquina a GitHub). Tests de `act_con_logs_page_test.dart`: G → «Estado gestión: Gestionado» y nunca «G»; nulo → «Estado gestión: null»; barra verde con G y azul con otro estado; vacío sin fila. Carpeta `activacion_contratos` 24/24; suite completa 260/260; `flutter analyze` sin errores ni warnings. **Pendiente:** push y verlo en dispositivo.

### 2026-11-18 · Estado de gestión en Logs: ERP, APP o «Sin gestión»
**Pedido:** `estadoGestion` ahora llega como `"ERP"`, `"APP"` o nulo; nulo se muestra «Sin gestión», no «null».
**Cambio:** `pages/act_con_logs_page.dart` (`_LogCard`): «Estado gestión: ERP» / «Estado gestión: APP» tal cual, con barra lateral en `brand400` (el color que el arquitecto puso en `67343d96`); nulo → «Estado gestión: Sin gestión», barra azul `info200`; vacío o solo espacios sigue oculto. Reemplaza el ajuste anterior («G» → «Gestionado», nulo «null», verde).
**También:** `67343d96` (del arquitecto) cambió el color a `brand400` sin tocar el test que esperaba `success400`; el test quedó al día.
**Evidencia:** MobileBaguer `7a0cae47`, pusheado (el acceso a GitHub volvió; `23f1d952` y `67343d96` ya estaban en `origin`). Tests: ERP, APP y nulo en la tarjeta; ERP y APP en `brand400`; nulo en azul y sin «null». `activacion_contratos` en verde; suite completa 261/261; `flutter analyze` sin errores ni warnings. **Pendiente:** verlo en dispositivo.

### 2026-11-18 · Fechas aaaa-mm-dd en las tarjetas y estado de gestión tal como llega de la API
**Pedido:** fechas de las tarjetas como 2026-11-11; «Sin gestión» no se veía con `""`; el valor gestionado no se fija en la app, la API lo envía como texto (`"ERP"`, `"APP"` o `""`, según respuesta real de DEV).
**Causa de «Sin gestión» invisible:** la API envía `""`, no `null`, y el ajuste anterior ocultaba la línea cuando venía vacía.
**Cambio:** `pages/act_con_logs_page.dart`: Inactivado (`aaaa-mm-dd  hh:mm`), Ingreso y Fin contrato en `aaaa-mm-dd`; los selectores Desde/Hasta siguen en `dd/mm/aaaa`. `estadoGestion` con texto se muestra tal cual y pinta la tarjeta en `brand400`, sin lista de valores en el código; nulo, vacío o solo espacios → «Estado gestión: Sin gestión» en azul.
**Evidencia:** MobileBaguer `47240103` (local; falta push). Tests: fechas en el nuevo formato; `""` y espacios → «Sin gestión»; un valor cualquiera («WEB») se muestra tal cual en `brand400`. `activacion_contratos` 26/26; suite completa 262/262; `flutter analyze` sin errores ni warnings. **Pendiente:** push y verlo en dispositivo.
