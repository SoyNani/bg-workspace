# AC-001 · Brainstorming — Activación de contratos: agregar un menú con Historial y Logs de inactivación, y mostrar Logs solo a quien tenga ACT_LOG

> **Fecha:** 2026-11-17 · **Tamaño:** acotado · **Nace de:** `dev`
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> necesito en el modulo de RRHH de activacion de contratos crees un sub modulo el cual se mostarra con el permiso de ACT_LOG y el menu sera con un menu parecido al que esta en gastos que se le da click a un icono y este abre opciones una para historial quie esta por defecto para todos los que tenga acceso y los que tengan el permiso de ACT_LOG se les mostrara el icono de logs con las vistas, el endpoint a consumir es Request URL
> https://connection.baguer.app/api/ContratosInactivos/log-inactivaciones?fechaDesde=2026-10-01&fechaHasta=2026-11-01
> (200 → `[]` en ese rango; rate limit 10 s. Respuesta: arreglo de `{ nit, codigo, nombres, nomina, centro, nombreCentro, fechaInactivo, fechaFinContratoReal, nombreJefe, fechaIngreso, estadoGestion }`. 400/401 con ProblemDetails.)
>
> — Arquitecto, chat `/iniciar`, 2026-11-17.

## 2. Terreno verificado

- **Front `flutter/MobileBaguer`:** el módulo existe en `presentation/modules/rh/activacion_contratos/` (Bloc `ActConBloc`, ruta `/activacion-contratos`, código de módulo `ACT_CON` en `modules_service.dart:58`). Ya hay un `ActConHistorialPage` con filtro desde/hasta (dos `showDatePicker`) y búsqueda; se abre con un `IconButton` `history_rounded` en el AppBar de `act_con_page.dart:62-67`, sin validar permisos. El cliente no consume `log-inactivaciones`.
- **Permisos en el front:** `PermissionHelper.hasPermission(modulo, submodulo, permiso)` (`core/utils/permission_helper.dart:41`) y `PermissionWrapper`. Hoy no hay ningún código `ACT_*` aparte del módulo `ACT_CON`.
- **Menú de Gastos:** `GastosMenuWidget` (`auditoria/gastos/widgets/gastos_menu_widget.dart:6`) es un speed dial con overlay borroso, específico de gastos y sin validar permisos. `gestion_sugeridos_menu_widget.dart` copia el patrón en vez de reutilizarlo.
- **Back `flutter/ConnectionAPI`:** `GET api/ContratosInactivos/log-inactivaciones` ya está en `origin/dev` (`ContratosInactivosController.cs:434`). Solo pide `[Authorize]`, sin validar ningún permiso. Las dos fechas son obligatorias, `hasta >= desde` (si no, 400), incluye los dos días, filtra por `fechaInactivo` y ordena de más reciente a más antiguo. Usa el SP `APP_GetLogInactivacionesByFecha` sobre `BERP_GESTIONHAuditoriaHuellainactivos`. El cuerpo del SP no está en el repo, así que los valores de `estadoGestion` no se pueden verificar desde el código.
- **Catálogo de permisos:** tablas `Mobile_APP_Submodulos`, `Mobile_APP_Permisos`, `Mobile_APP_UsuarioSubmodulos` y `Mobile_APP_UsuarioPermisos`. `ACT_LOG` no existe y hay que darlo de alta.
- **Legacy:** no tiene activación de contratos. **Linaje:** ninguna rama `feature/*` sin mergear toca RR. HH. El repo local de MobileBaguer está en `feature/unificar-permisos`, 75 commits detrás de `origin/dev` y con cambios locales.
- **Glosario:** no hay términos de contratos ni de menús.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | ¿Qué valores puede tomar `estadoGestion`? | descartada: D12 lo muestra tal como llega; queda como deuda en la spec §8 |
| 2 | ¿La API valida `ACT_LOG`? | resuelta en D8 |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Nace de `dev` en `flutter/MobileBaguer`; `ConnectionAPI` no cambia de código | El endpoint ya está en `origin/dev` y ninguna rama sin mergear toca RR. HH. | 2026-11-17 |
| D2 | Tamaño acotado | Cambia un flujo existente con tres resultados nuevos: menú, vista de logs y permiso | 2026-11-17 |
| D3 | REQ nuevo, no hijo | Activación de contratos no tiene REQ en el método; la vista y el endpoint son nuevos | 2026-11-17 |
| D4 | `ACT_LOG` es un submódulo de `ACT_CON` (`Mobile_APP_Submodulos`) | Para dar acceso a los logs basta con asignar el submódulo al usuario | 2026-11-17 |
| D5 | El reloj de la barra superior se cambia por un botón flotante que despliega opciones con fondo borroso, como en Gastos: Historial para todos y Logs solo con `ACT_LOG`. Es un widget propio del módulo, sin tocar Gastos | Copia el patrón conocido sin agrandar el REQ | 2026-11-17 |
| D6 | La vista de Logs abre con los últimos 30 días (hoy − 30 hasta hoy). Tiene filtro desde/hasta igual al Historial y búsqueda local por nombre, NIT o código | Elección del arquitecto | 2026-11-17 |
| D7 | Cada registro es una tarjeta de solo lectura con los 11 campos; tocarla no hace nada | El endpoint ya trae todo y no hace falta pantalla de detalle | 2026-11-17 |
| D8 | Solo la app valida `ACT_LOG`; la API sigue sin validarlo y `ConnectionAPI` no se toca | «La API es transparente» (arquitecto) | 2026-11-17 |
| D9 | El arquitecto da de alta `ACT_LOG` en la base y lo asigna; el REQ no trae script SQL | Elección del arquitecto | 2026-11-17 |
| D10 | Textos: opción «Logs» en el menú y título «Logs de inactivación» en la vista | Claro para el usuario sin alargar el menú | 2026-11-17 |
| D11 | Revisa a D5: el menú es igual al de Gastos. El reloj de la barra se cambia por ☰ verde lima, que al abrir pasa a ✕, y las opciones bajan arriba a la derecha sobre fondo borroso: Historial para todos y Logs solo con `ACT_LOG`. No hay botón flotante | El inventario mostró que Gastos no usa botón flotante; variante A del mockup aprobada | 2026-11-17 |
| D12 | La etiqueta de estado de gestión muestra el texto tal como llega, siempre en el azul de acento de la app | Los valores posibles no se conocen | 2026-11-17 |
| D13 | Tarjeta de log: nombre, NIT con la etiqueta de estado y, debajo, una lista alineada a la izquierda (ícono + texto, sin cajas): inactivado (fecha y hora), jefe, código, centro de costos, nómina, ingreso y fin de contrato | Pedido del arquitecto sobre el mockup | 2026-11-17 |
