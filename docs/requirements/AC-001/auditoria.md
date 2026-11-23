# Auditoría AC-001 — Activación de contratos: menú con Historial y Logs de inactivación según ACT_LOG

> Auditor: Claude Code (subagente `auditor`, contexto limpio) / Opus 5.5 · Fecha: 2026-11-17
> Implementó: Claude Code / orquestador opus, ejecutores sonnet (T1) y opus (T2) según el plan · HEAD: `0b400e82`
> Panel: R1, R2, R3, R6, R7 (sin subagentes: el consolidador cubrió los focos en serie) · Contraste: `spec.md` + `plan.md` + mockup `docs/mockups/AC-001-logs-inactivacion.html` (variante A) · Fidelidad de interfaz: **NO VERIFICADA → /qa**
> Base auditada:
> - `worktrees/AC-001/flutter/MobileBaguer` (`feature/AC-001` @ `0b400e82` vs `origin/dev` @ `6927bdde`, merge-base = punta de `origin/dev`: la base no recibió cambios desde que se implementó)
>
> Sesgo declarado: el auditor es el mismo modelo que orquestó la implementación, pero en sesión y contexto distintos.

## Veredicto: APPROVED

**NO VERIFICADO: fidelidad de interfaz (R6).** No hubo sesión para levantar la app, así que no hay capturas a 390 px frente al mockup. La parte visual no se da por cerrada y pasa a `/qa` con la lista de §Limitaciones.

En código y en pruebas, el REQ cumple los 7 resultados de spec §2 y los 11 criterios de §3. El diff se queda en los 14 archivos del plan. `ConnectionAPI` y Gastos no cambian, y el Historial no cambia. Corrí la suite completa (257/257) y los tests del REQ (25/25), todos en verde. `flutter analyze` sobre los archivos tocados no da errores, y en los archivos nuevos solo marca `withOpacity` deprecado, igual que el resto del módulo. No hay P0 ni P1. Quedan 3 P2 que debe revisar el arquitecto: dos son diferencias de interfaz deducidas del código, que `/qa` confirma con captura, y una es el texto del error. También hay 3 P3.

## Hallazgos

### P2 — Logs: el mensaje de error es el texto técnico en inglés de Dio y no el aviso en español del mockup

**Archivos:**
- `lib/data/activacion_contratos/datasources/act_con_api_service.dart:127`
- `lib/presentation/modules/rh/activacion_contratos/pages/act_con_logs_page.dart:81` y `:600-607`
- `docs/mockups/AC-001-logs-inactivacion.html:122` (estado Error: «Demasiadas solicitudes. Intenta de nuevo en unos segundos.»)
- `docs/requirements/AC-001/spec.md` §3 criterio 10

**Qué pasa:** el servicio lanza `Exception('Error al obtener logs de inactivación: ${e.message}')`. Ante un 429, `e.message` de dio 5.9.0 es el texto de `DioException.badResponse`: «This exception was thrown because the response has a status code of 429 and RequestOptions.validateStatus was configured to throw…», varias líneas en inglés. Eso es lo que aparece debajo de «No se pudo cargar». Con un 400, el `Mensaje` en español que manda la API también se pierde, porque no se lee `e.response.data`.

**Impacto real:** «No se pudo cargar» y «Reintentar» funcionan y el estado se recupera. Lo que no coincide con el mockup es el texto secundario. Rúbrica: (1) lo dispara una ráfaga de más de 10 solicitudes en 10 s al mismo endpoint desde la misma IP (`ApplicationServicesExtension.cs:201-222` de `ConnectionAPI`, `Endpoint="*"`, `EnableEndpointRateLimiting`). (2) Cae dentro del universo de este REQ: el criterio 10 nombra el límite de solicitudes. (3) Hay mitigación (Reintentar con las mismas fechas) y el texto copia el patrón del Historial (`act_con_historial_page.dart:70`), que la spec pide calcar. El mockup dice «Datos de ejemplo» y la spec solo pide «el mensaje», sin decir cuál. Por eso queda en P2 y no en P1.

**Fix esperado:** en `getLogInactivaciones`, mapear `DioException` a un texto en español: 429 → «Demasiadas solicitudes. Intenta de nuevo en unos segundos.», 400 → el `Mensaje` de la respuesta, sin red → «Sin conexión». Es local al REQ y no toca el Historial. Recomendado para corregir ahora.

---

### P2 — Menú ☰: con el menú abierto el ícono se ve como «+» y no como ✕ (deducido del código, sin captura)

**Archivos:**
- `lib/presentation/modules/rh/activacion_contratos/pages/act_con_page.dart:98-103`
- `lib/presentation/modules/auditoria/gastos/pages/gastos_page.dart:308-313` (mismo código)
- `docs/requirements/AC-001/spec.md` §3 criterio 3 y D11 · mockup `:80` (`close` sin rotar)

**Qué pasa:** con el menú abierto se pinta `Icons.close` dentro de un `AnimatedRotation(turns: 0.125)`. Una ✕ girada 45° se ve como «+». Es la copia literal de Gastos (D11, «igual que en Gastos»), pero el criterio 3 y el mockup dibujan ✕. El test `act_con_menu_permisos_test.dart` solo comprueba que el ícono es `Icons.close`, no cómo se ve.

**Impacto real:** el ícono sigue cerrando el menú y el tooltip dice «Cerrar menú». La contradicción está en el contrato mismo: Gastos, que es la referencia, muestra «+». Es un tema de estilo, por eso P2. Lo marco también como **GAP DE SPEC**: el arquitecto decide si gana «igual que Gastos» o la ✕ del mockup.

**Fix esperado:** si gana el mockup, `turns: 0.0` o quitar el `AnimatedRotation` cuando el ícono es `close`. Si gana Gastos, no se cambia nada y se anota en la spec. Recomendado para decidir ahora. `/qa` lo confirma con captura.

---

### P2 — Menú ☰: las opciones quedan unos 56 px más abajo que en el mockup (deducido del código, sin captura)

**Archivos:**
- `lib/presentation/modules/rh/activacion_contratos/widgets/act_con_menu_widget.dart:48`
- `docs/mockups/AC-001-logs-inactivacion.html:22` y `:87` (overlay desde 56 px y `.dial top:14px`, es decir, 70 px desde el borde superior del teléfono)

**Qué pasa:** el menú vive en el `Stack` del `body`, que empieza debajo de la barra, y se ubica con `Positioned(top: 70)`. Las opciones quedan a 70 px por debajo de la barra. En el mockup quedan a 14 px. Gastos tiene la misma geometría (body con `top: 70`), así que el mockup supuso que ese 70 se contaba desde el borde de la pantalla.

**Impacto real:** es layout y no cambia lo que el usuario entiende.

**Fix esperado:** `top: 14` (y el equivalente en horizontal) para calcar el mockup, o aceptar la geometría de Gastos y anotarlo. `/qa` lo confirma con captura a 390 px.

---

### P3 — La flecha atrás de la barra sale de la pantalla con el menú abierto

**Archivos:**
- `lib/presentation/modules/rh/activacion_contratos/pages/act_con_page.dart:85` (`Navigator.of(context).pop()` no consulta `PopScope`)
- Contraste: `gastos_page.dart:285` (la flecha llama a `_handleBackNavigation`, que cierra el menú primero)

**Qué pasa:** el botón atrás del sistema cierra el menú primero (está probado), pero la flecha de la barra hace `pop()` directo. El overlay no tapa la barra, así que la flecha queda tocable con el menú abierto.

**Impacto real:** bajo. Sale de la pantalla en lugar de cerrar el menú, y no se pierde nada.

**Fix sugerido:** `onPressed: () => Navigator.of(context).maybePop()`, que respeta `canPop`.

---

### P3 — Código, centro y nómina nulos se muestran como «0» o vacíos (GAP DE SPEC)

**Archivos:**
- `lib/data/activacion_contratos/models/log_inactivacion_api_model.dart:33-37`
- `repos/flutter/ConnectionAPI/Domain/Entities/RRHH/LogInactivacionEntity.cs` (`Codigo decimal?`, `Nomina string?`, `Centro int?`, `NombreCentro string?`)
- `docs/requirements/AC-001/spec.md` §6 (solo declara nulo `estadoGestion`)

**Qué pasa:** la API declara anulables esos cuatro campos. La app los convierte a `0` o `''`, y la tarjeta muestra «Código: 0», «Centro de costos: 0 - » o «Nómina: ». No consulté la base para saber cuántas filas vienen así: `NO VERIFICADO`.

**Impacto real:** es cosmético y depende de los datos. La app no se cae.

**Fix sugerido:** volver anulables esos campos y omitir la fila, como ya se hace con jefe y fechas, y corregir spec §6.

---

### P3 — Sin test de los límites de los selectores de fecha (criterio 6)

**Archivos:**
- `lib/presentation/modules/rh/activacion_contratos/pages/act_con_logs_page.dart:112-138`

**Qué pasa:** el código cumple el criterio 6 (Desde ≤ Hasta, Hasta entre Desde y hoy, y cambiar una fecha vuelve a consultar), pero ningún test fija `firstDate` y `lastDate`. El implementador ya lo había anotado.

**Fix sugerido:** un widget test que abra cada picker y compruebe que el día posterior al límite está deshabilitado.

## Verificaciones ejecutadas

- Revisión estática focalizada en:
  - `act_con_logs_page.dart`: carga inicial, guarda contra respuestas viejas (`_peticion`), filtro local, contador, estados, formatos de NIT y fechas, y selectores.
  - `act_con_page.dart` y `act_con_menu_widget.dart`: ☰/✕, overlay, orden de las opciones, `PopScope` y navegación con la transición de antes.
  - Permiso: `context.hasSubmoduleAccess('ACT_CON','ACT_LOG')` → `UserEntity.tieneSubmodulo` (`user.dart:42`). `SessionCubit` se provee en la raíz (`app.dart:25`). `ACT_CON` es el código real del módulo (`modules_service.dart:60`).
  - Capa de datos: ruta, query `yyyy-MM-dd`, parseo de nulos, `Either` y registro en `service_locator`.
  - Contrato contra `repos/flutter/ConnectionAPI` (rama `dev`, sin diferencias con `origin/dev` en el controller ni en la entidad): `ContratosInactivosController.cs:434-449`, la entidad y el rate limit. Las fechas `DateTime` de Dapper salen sin `Z`, así que el riesgo de «hora con Z» anotado en el plan no aplica con el backend actual.
  - Mockup variante A comparado con el código: textos, íconos, colores, orden de las filas de la tarjeta y estados. Coinciden salvo los P2 de arriba.
- Validación sintáctica:
  - `flutter analyze` sobre los archivos tocados: 0 errores. En los archivos nuevos solo aparece el aviso de `withOpacity` deprecado. Los demás avisos (`act_con_api_service.dart:156/184`, `act_con_bloc.dart:177`, `act_con_contrato_card.dart:25`) son de código que ya existía (PREEXISTENTE).
- Pruebas ejecutadas:
  - `flutter test` (suite completa)
  - `flutter test test/data/activacion_contratos test/presentation/activacion_contratos`
- Validación contra BD real: no aplicó. El REQ no tiene SQL y PROD no se tocó.

## Resultado de pruebas

- Suite completa: **257/257 en verde** («All tests passed!», exit 0), ejecutada por el auditor.
- Tests del REQ: **25/25 en verde**: 4 del ApiService, 13 de la vista Logs y 8 del menú con permisos.
- Los tests cubren los criterios 1 a 5 y 7 a 11. El criterio 6 está en el código pero sin test (P3).

## Limitaciones de verificación

- **R6 NO VERIFICADO.** Pendiente para `/qa`: capturas a 390 px, lado a lado con el mockup, de:
  1. Activación de Contratos con el menú cerrado (☰ verde lima y sin reloj).
  2. Menú abierto con usuario **con** `ACT_LOG` (Historial arriba de Logs): forma del ícono de cierre (P2), altura de las opciones (P2), blur y oscurecido.
  3. Menú abierto con usuario **sin** `ACT_LOG` (solo Historial).
  4. Logs con datos: filtros 30 días, buscador, contador y tarjeta (NIT con puntos, etiqueta de estado, lista de 7 filas).
  5. Logs cargando, vacío («Sin registros en este periodo»), búsqueda sin resultados con «ZULUAGA» y error (forzar 429 con más de 10 ↻ en 10 s y ver el texto, P2).
  6. Historial abierto desde el menú, sin cambios.
- Dispositivo con y sin `ACT_LOG` real: depende de OPS-AC-001-1.
- Frecuencia de `codigo`, `centro` y `nomina` nulos en el log: no consultada.

## Riesgos residuales

1. La API no valida `ACT_LOG` (D8, deuda aceptada): cualquier usuario autenticado puede llamar al endpoint. R7 no encontró nada más en el diff: no hay secretos, la entrada de usuario solo va como fechas formateadas y la búsqueda es local.
2. El rate limit es por IP y por endpoint: si muchos usuarios salen por la misma IP de la red de la empresa, el estado de error puede verse más seguido de lo esperado.
3. Hasta que OPS-AC-001-1 se ejecute, nadie ve «Logs». El resto del menú funciona igual.

**P2 recomendados para `/post-auditoria`** (máximo 3; el arquitecto marca cuáles entran): (1) mensaje de error en español, (2) decidir entre ✕ y «+», (3) altura de las opciones del menú. Sin marca no bloquean.

Siguiente: `/qa AC-001` en sesión nueva.

---

# Correcciones post-auditoría

> Completar esta sección solo cuando se ejecute `/post-auditoria`.

## Mapeo Hallazgo → Cambio → Archivo(s) → Evidencia

| # | Sev | Cambio aplicado | Archivo(s) | Evidencia |
|---|---|---|---|---|

## Pruebas ejecutadas

## Riesgos residuales

---

# Re-auditoría final

> Completar esta sección solo cuando se ejecute `/re-auditoria`.

## Hallazgo → Estado → Evidencia

| # | Sev | Hallazgo | Estado | Evidencia |
|---|---|---|---|---|

## Pruebas ejecutadas (re-auditoría)

## Verificaciones y limitaciones

## Riesgos residuales (post-corrección)

## Veredicto final: APPROVED | CHANGES_REQUESTED
