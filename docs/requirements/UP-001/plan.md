# Plan · UP-001 · Gestión de permisos: que el jefe inmediato pueda adjuntar el soporte después a un permiso de un empleado

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/UP-001-soporte-posterior.html` (variante A) · **Aprobado:** 2026-11-11
> **Linaje:** `feature/UP-001` nace de `feature/unificar-permisos` por repo: `flutter/MobileBaguer` → `feature/unificar-permisos`. Tren: `feature/unificar-permisos` → `feature/UP-001`, un solo PR hacia `dev`.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** `feature/unificar-permisos` con commit y push (OPS-UP-001-1)
> **Reparto:** una persona

## Restricciones

- No regresión en Gestión de permisos: aprobar, rechazar, selección masiva de gerencia, «Mis pendientes», estadísticas, vacaciones y el botón «Solicitar» funcionan igual. Quien entra solo con `PERM_NOM` ve la pantalla como hoy.
- La hoja «Soportes del permiso» es compartida con el módulo CEO: «Eliminar» queda apagado por defecto y solo Gestión de permisos lo enciende para el jefe. CEO no cambia.
- Solicitud de permisos (módulo propio y su botón en Gestión) no cambia: búsqueda por NIT, historial y selector de adjuntos se reutilizan sin alterar su comportamiento allí.
- La API externa (`apibaguer.azurewebsites.net`) no se toca; sin SQL. Auditar soportes y la app legacy quedan fuera (spec §4).
- Archivos LF; `service_locator.dart` pasa de 2.500 líneas: registrar en el bloque del flavor empresa.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «El jefe inmediato ve en Gestión de permisos las pestañas «Por aprobar» y «Soportes»; quien entra solo con `PERM_NOM` ve la pantalla como hoy, sin pestañas.» | T1 |
| «En «Soportes», el jefe busca a un empleado por NIT y ve su tarjeta y su historial de permisos de los últimos 15 días, con estado, fechas y estado del soporte.» | T1 |
| «Los permisos que esperan soporte posterior muestran «Falta soporte» y el botón «Adjuntar soporte»; los que ya tienen soporte muestran «Con soporte» y «Ver soportes».» | T1, T2 |
| «El jefe adjunta un soporte (foto de cámara, foto de galería o PDF de hasta 5 MB, con descripción opcional), lo confirma y el permiso pasa a «Soporte enviado».» | T2 |
| «En la lista «Por aprobar», la tarjeta de un permiso sin soporte muestra «Adjuntar soporte», que abre la misma hoja de adjuntar.» | T3 |
| «En «Ver soportes», el jefe ve los soportes del permiso y elimina, con confirmación, los soportes posteriores que adjuntó él.» | T1, T4 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 0 | OPS-UP-001-1 | — | `git log origin/feature/unificar-permisos -1` muestra el commit de la unificación |
| 1 | T1 | — | Llamada real al historial con `idPermiso` y banderas; pestañas e historial vistos en el dispositivo con un usuario `PERMISO` y uno solo `PERM_NOM` |
| 2 | T2 | — | Un soporte posterior enviado a un permiso real de prueba aparece en «Ver soportes» |
| 3 | T3, T4 | T3 ∥ T4 | Adjuntar desde la tarjeta y eliminar un soporte propio, en el dispositivo; CEO sin «Eliminar» |

---

### Task 1: Pestaña «Soportes» con búsqueda por NIT e historial
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** OPS-UP-001-1
**Ejecutor:** opus · regla de visibilidad por submódulo y supuesto D8 que hay que verificar primero
**Qué entrega:** El jefe inmediato (`PERMISO`) ve en Gestión de permisos las pestañas «Por aprobar» y «Soportes»; quien entra solo con `PERM_NOM` no ve pestañas. En «Soportes» busca un empleado por NIT y ve su tarjeta y su historial con «Falta soporte» (con el botón «Adjuntar soporte», aún sin acción) o «Con soporte» (con «Ver soportes», que abre la hoja que ya existe), y los estados de carga, NIT no encontrado, sin permisos y error.
**Files:**
- Modify: `lib/presentation/modules/nomina/permisos/pages/permisos_nomina_page.dart` — pestañas solo para `PERMISO`; la pestaña «Por aprobar» es la lista actual; el botón «Solicitar» en las dos.
- Modify: `lib/core/services/modules_service.dart` — consulta «el usuario es jefe inmediato» (tiene `PERMISO`), junto a las de la unificación.
- Create: `lib/presentation/modules/nomina/permisos/soportes/bloc/soportes_posterior_bloc.dart` (+ `_event.dart`, `_state.dart`) — buscar empleado y cargar historial.
- Create: `lib/presentation/modules/nomina/permisos/soportes/widgets/soportes_tab.dart` — buscador, tarjeta del empleado e historial según el mockup.
- Create: `lib/presentation/modules/nomina/permisos/soportes/widgets/historial_soporte_item.dart` — ítem del historial con etiqueta y botón de soporte.
- Modify: `lib/domain/solicitud_permisos/entities/historial_permiso_entity.dart` y `lib/data/solicitud_permisos/models/historial_permiso_model.dart` — `idPermiso`, `requiereSoporte`, `tareaSoporte`, `validaSoporte` (opcionales, sin romper el panel de historial de Solicitud).
- Modify: `lib/core/di/service_locator.dart` — registrar el bloc.
- Create: `test/data/solicitud_permisos/historial_permiso_model_test.dart`, `test/presentation/nomina/soportes_posterior_bloc_test.dart`.
**Contrato:** `GET PermisosNomina/estadisticas/{nit}/H` (API externa, `ApiType.extraCupo`) devuelve por ítem `fechaSolicitud, desde, hasta, motivo, estadoPermiso` y, según el readme, `idPermiso`, `requiereSoporte`, `tareaSoporte`, `validaSoporte`. «Falta soporte» = `tareaSoporte` verdadero (D7); «Con soporte» = el permiso tiene soporte según la respuesta. Búsqueda del empleado: la misma de Solicitud de permisos (`get_empleado_por_nit_usecase`). Textos del mockup literales.
**Costura de prueba:** `historial_permiso_model_test` (fromJson con y sin los campos nuevos, nombres reales de la respuesta) y `soportes_posterior_bloc_test` con `bloc_test` + `mocktail` (NIT encontrado con historial, NIT no encontrado, historial vacío, error).
**Verificación:** primero, una llamada real al historial con un NIT de prueba y la evidencia de la respuesta: si no trae `idPermiso` o `tareaSoporte`, **parar la task** y reportar (D8). Luego `flutter test` de los dos archivos en verde, `flutter analyze` sin errores nuevos y la pantalla vista con un usuario `PERMISO` y uno solo `PERM_NOM`.
- [ ] Hecha · evidencia: código en `aefc953c`; 20/20 tests (modelo 13, bloc 7), analyze sin nuevos, LF. **Pendiente del arquitecto:** llamada real D8 (la sesión no tiene permiso para autenticarse contra la API de PROD) —confirmar también qué campo indica «tiene soporte», hoy `conSoporte = requiereSoporte && !tareaSoporte`— y pantalla con usuario `PERMISO` y solo `PERM_NOM`. Notas de revisión (P2, sin tocar): helpers de línea de tiempo copiados del panel de historial de Solicitud; bloc sin `restartable`; el historial no se recarga al volver de «Solicitar»; «Soportes» sin `maxWidth` propio en horizontal. Desvío: `EmpleadoNoEncontradoFailure` (subclase de `ServerFailure`) y su uso en `solicitud_permisos_repository_impl.dart` para distinguir NIT no encontrado; Solicitud se comporta igual.

### Task 2: Adjuntar soporte posterior desde el historial
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · hoja, confirmación y llamada a un endpoint que ya existe
**Qué entrega:** En el historial, «Adjuntar soporte» abre una hoja con el permiso, el archivo (foto de cámara, galería o PDF de hasta 5 MB) y una descripción opcional. Al confirmar se envía como soporte posterior; con éxito sale el aviso y el permiso pasa a «Soporte enviado» con «Ver soportes»; con error sale el mensaje del sistema y la hoja conserva lo escrito.
**Files:**
- Create: `lib/presentation/modules/nomina/permisos/soportes/widgets/adjuntar_soporte_sheet.dart` — hoja de adjuntar (selector de Solicitud reutilizado, descripción con contador de 200).
- Create: `lib/presentation/modules/nomina/permisos/soportes/widgets/confirmar_soporte_sheet.dart` — confirmación según el mockup.
- Create: `lib/presentation/modules/nomina/permisos/soportes/bloc/adjuntar_soporte_cubit.dart` (+ estado) — archivo, descripción, envío.
- Create: `lib/domain/nomina/usecases/asociar_soporte_posterior_usecase.dart` — caso de uso.
- Modify: `lib/data/nomina/source/permiso_nomina_api_service.dart`, `lib/data/nomina/repositories/permiso_nomina_repository.dart`, `lib/domain/nomina/interfaces/permiso_nomina_repository_interface.dart` — llamada `AsociarSoporte`.
- Modify: `lib/core/constants/api_urls.dart` — ruta `PermisosNomina/AsociarSoporte`.
- Modify: `lib/presentation/modules/nomina/permisos/soportes/widgets/soportes_tab.dart` y el bloc de T1 — abrir la hoja y marcar «Soporte enviado» al terminar.
- Modify: `lib/core/di/service_locator.dart` — registros.
- Create: `test/presentation/nomina/adjuntar_soporte_cubit_test.dart`.
**Contrato:** `POST PermisosNomina/AsociarSoporte` (API externa, `ApiType.extraCupo`, JSON) con body `{"idPermiso": 1234, "descripcion": "Constancia de la cita" | null, "usuario": "<usuario de la sesión>", "esPosterior": true, "soporte": "<base64>", "extensionSoporte": ".pdf"}` → `{"isSuccess": true, "result": null, "message": null}`. `isSuccess` falso o error HTTP = error con `message` si viene. Archivo: misma regla que Solicitud (foto `imageQuality` 80, PDF ≤ 5 MB con «El PDF no puede superar los 5 MB.»). Botón deshabilitado sin archivo.
**Costura de prueba:** `adjuntar_soporte_cubit_test` con `bloc_test` + `mocktail`: sin archivo no envía; envía el body con `esPosterior: true` y el usuario de sesión; éxito; `isSuccess` falso conserva archivo y descripción.
**Verificación:** `flutter test` en verde; en el dispositivo, adjuntar un PDF a un permiso de prueba con «Falta soporte» y verlo luego en «Ver soportes» con fecha y usuario del jefe.
- [ ] Hecha · evidencia: código en `c94df0cc`, sobre T1 sin verificar; 45/45 tests (cubit 14 con usuario nulo/vacío, hoja 4, api+repo 5, bloc T1 +3), analyze sin nuevos, LF. `AsociarSoporte` solo con mocks. **Pendiente del arquitecto:** adjuntar en el dispositivo contra un permiso real (escribe en PROD). Desvíos aceptados en revisión: error de PDF > 5 MB bajo el campo (el SnackBar quedaría tapado por la hoja); «Descripción» en la confirmación solo si tiene texto; toast con el primer nombre; sin usuario de sesión no se envía (no se usa «Movil»); `SoportePermisoSection` gana `onError` opcional (Solicitud igual). P2 anotados: la hoja muestra «PDF adjunto» sin el nombre del archivo; la marca «Soporte enviado» se pierde al buscar de nuevo; helpers de fecha y color públicos en `HistorialSoporteItem`; los dos toasts repiten bloque. **Ajuste 2026-11-12 (pedido de la arquitecta), `8eab786f`:** tras subir el soporte la tarjeta seguía en «Falta soporte», porque `tareaSoporte` sigue en verdadero hasta que se valida y la marca local se perdía al buscar de nuevo. Ahora el bloc consulta `PermisosNomina/Soportes` para cada permiso con `tareaSoporte`; si hay un soporte posterior no rechazado (`soportePost != false` y `aceptado != false`), la tarjeta muestra «Soporte cargado» y «Ver soporte», que abre la hoja de soportes con la imagen de `soportepermisos/{nombre}`. Si la consulta falla, queda «Falta soporte». Tests: bloc 15 (4 nuevos), tarjeta +1; suite 79/79. Ajuste `f6ff9541`: la tarjeta de pendientes también consulta `PermisosNomina/Soportes` (cubit `SoportesCargadosCubit`, solo para el jefe inmediato) y no ofrece «Adjuntar soporte» si ya hay soporte posterior cargado; «Ver soportes» se mantiene. Regla compartida en `soporte_posterior_cargado.dart`. Cubit 6 tests; suite 85/85. Ajuste `c0b0f7be`: «Ver soportes» fallaba con «Error al cargar soportes»; ahora `PermisosNomina/Soportes` se llama con `idPermiso` y `usuario` (vacío, como la URL que responde) y `SoportePermisoModel` lee banderas bool, 1/0 o S/N, números como texto y claves PascalCase. 4 tests; suite 89/89. Ajuste `24464b02`: causa confirmada con el log de la arquitecta: la API responde `{isSuccess, result: {..., soportes: [...]}, message}` y la app solo aceptaba una lista; ahora lee `result.soportes` (y sigue aceptando lista) y con `isSuccess` falso lanza el `message`. 2 tests; suite 91/91.

### Task 3: «Adjuntar soporte» en la tarjeta de un permiso pendiente
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T2
**Ejecutor:** sonnet · botón en una tarjeta existente que reutiliza la hoja de T2
**Qué entrega:** En «Por aprobar», la tarjeta de un permiso sin soporte muestra «Adjuntar soporte» al lado de «Ver soportes», solo para el jefe inmediato. Abre la misma hoja de adjuntar y, al terminar con éxito, la lista se recarga y la tarjeta ya no muestra el botón.
**Files:**
- Modify: `lib/presentation/modules/nomina/permisos/widgets/permiso_card_widget.dart` — fila «Ver soportes» + «Adjuntar soporte» según el mockup.
- Modify: `lib/presentation/modules/nomina/permisos/widgets/permisos_nomina_list.dart` y `pages/permisos_nomina_page.dart` — pasar la acción y recargar al volver.
- Modify: `test/presentation/nomina/adjuntar_soporte_cubit_test.dart` solo si hace falta un caso con datos de la tarjeta.
**Contrato:** visible si el usuario tiene `PERMISO` y el permiso no tiene soporte (`tieneSoporte` falso, D7). La hoja recibe `idPermiso`, empleado, motivo y fechas del permiso de la tarjeta. Recarga: `LoadPermisosPendientes(page: 1, isRefresh: true)` con el filtro actual.
**Costura de prueba:** verificación manual en el dispositivo (la tarjeta no tiene harness de widget); la lógica de envío ya está cubierta por el test de T2.
**Verificación:** con un permiso pendiente sin soporte, el botón aparece, se adjunta y la tarjeta queda solo con «Ver soportes»; con `PERM_NOM` el botón no aparece; aprobar y rechazar siguen funcionando.
- [ ] Hecha · evidencia: código en el commit «adjuntar soporte desde la tarjeta pendiente (UP-001 T3)», sobre T2 sin verificar; 47/47 tests (mapeo `PermisoNominaEntity` → datos de la hoja, 2 casos), analyze sin nuevos, LF; la hoja de T2 se reutiliza sin duplicar. **Pendiente del arquitecto:** verificación en el dispositivo (escribe en PROD) y confirmar que la API devuelve `soporte = "Si"` tras adjuntar. P2 anotados: la recarga conserva solo `soloGerencia` (igual que el FAB «Solicitar»); separación de 12 px entre botones (mockup 8); recarga duplicada con el FAB; el mapeo deja `tareaSoporte` en falso (la hoja no lo usa). Matiz de glosario: en la tarjeta la app sí decide con `tieneSoporte` (D7).

### Task 4: Eliminar un soporte posterior propio desde «Ver soportes»
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T2
**Ejecutor:** opus · regla de qué líneas se pueden eliminar y hoja compartida con CEO
**Qué entrega:** En «Ver soportes» abierto desde Gestión de permisos, cada soporte posterior que adjuntó el jefe muestra «Eliminar». Tras confirmar, el soporte sale de la lista y aparece «El soporte fue eliminado.»; si el sistema lo rechaza, se muestra su mensaje y el soporte sigue. Desde el módulo CEO la hoja se ve igual que hoy.
**Files:**
- Modify: `lib/presentation/modules/ceo/permisos/widgets/soportes_bottom_sheet.dart` y `soporte_item_widget.dart` — parámetro opcional para permitir eliminar (apagado por defecto), botón «Eliminar» y diálogo de confirmación.
- Modify: `lib/presentation/modules/ceo/permisos/bloc/soportes_bloc.dart` — evento de eliminar y recarga.
- Create: `lib/domain/nomina/usecases/eliminar_soporte_usecase.dart` — caso de uso.
- Modify: `lib/data/nomina/source/permiso_nomina_api_service.dart`, `lib/data/nomina/repositories/permiso_nomina_repository.dart`, `lib/domain/nomina/interfaces/permiso_nomina_repository_interface.dart`, `lib/core/constants/api_urls.dart` — llamada `EliminarSoporte`.
- Modify: `lib/presentation/modules/nomina/permisos/widgets/permiso_card_widget.dart` y `soportes/widgets/historial_soporte_item.dart` — abrir la hoja con eliminar encendido cuando el usuario es jefe.
- Modify: `lib/core/di/service_locator.dart` — registros.
- Create: `test/presentation/ceo/soportes_bloc_eliminar_test.dart`.
**Contrato:** `POST PermisosNomina/EliminarSoporte` (API externa, JSON) con `{"idLinea": 77, "usuario": "<usuario de la sesión>"}` → `{"isSuccess": true, "result": null, "message": null}`. «Eliminar» visible si la hoja lo permite **y** la línea tiene `soportePost` verdadero **y** su `usuario` es el de la sesión (sin distinguir mayúsculas). Datos de la línea: `GET PermisosNomina/Soportes?idPermiso=` (entidad `SoportePermiso`, ya trae `idLinea`, `soportePost`, `usuario`).
**Costura de prueba:** `soportes_bloc_eliminar_test` con `bloc_test` + `mocktail`: eliminar con éxito recarga la lista; `isSuccess` falso emite el mensaje y conserva la línea. Regla de visibilidad cubierta con un test de la función que decide (línea propia posterior, ajena, no posterior, hoja sin permiso).
**Verificación:** `flutter test` en verde; en el dispositivo, eliminar el soporte creado en T2 y ver que el permiso vuelve a «Falta soporte»; abrir «Ver soportes» desde CEO y confirmar que no hay «Eliminar».
- [ ] Hecha · evidencia: código en `1dac6a7f`, sobre T2 y T3 sin verificar; 64/64 en las carpetas tocadas (bloc eliminar 5, regla de visibilidad 6, api+repo 5, bloc Soportes +1); suite completa del repo 74/74; analyze sin nuevos; LF. `EliminarSoporte` solo con mocks. **Pendiente del arquitecto:** eliminar en el dispositivo (borra en PROD), ver que el permiso vuelve a «Falta soporte» y que CEO no muestra «Eliminar». Corrección de revisión: `soporte_toast.dart` movido a `lib/presentation/shared/widgets/` para romper el ciclo CEO ↔ nómina. Desvíos: `SoportesBottomSheet.show` devuelve `Future<bool>` («hubo cambios») y recibe `usuarioQuePuedeEliminar` (nulo = igual que hoy); evento nuevo `SoportesPosteriorSoporteEliminado` para que el permiso vuelva a «Falta soporte»; si la recarga falla tras eliminar, la línea se quita de la lista local. P2 anotados: `EliminarSoporteUseCase?` opcional en `SoportesBloc`; estados `SoportesEliminado` y `SoportesEliminarError` heredan de `SoportesLoaded`; el chip «Posterior» depende de que se pueda eliminar, no de `soportePost`; import relativo en la hoja de CEO.

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-UP-001-1 | Commit y push de `feature/unificar-permisos` en `flutter/MobileBaguer` (hoy los cambios están sin commit) | arquitecto | antes de `/implementar` |
| OPS-UP-001-2 | Configurar el remoto del repo del workspace para hacer push de `docs/` (hoy no tiene remoto) | arquitecto | antes de que el equipo tome el REQ |

## Riesgos residuales

- D8: si el historial no trae `idPermiso` o `tareaSoporte`, T1 se detiene y las tasks siguientes quedan bloqueadas hasta que quien mantiene la API externa los agregue.
- La API externa no está en el workspace: si `AsociarSoporte` o `EliminarSoporte` exigen algo que el readme no documenta (otro content-type, autorización), se descubre en T2 o T4 con la llamada real.
- `test/` figura como no versionado en el `AGENTS.md` del repo (POR CONFIRMAR): los tests nuevos pueden no quedar en el PR si sigue ignorado; `/implementar` lo revisa antes de T1.
- Probar en el dispositivo exige un usuario jefe con permisos de empleados que tengan soporte posterior pendiente en la API real.
