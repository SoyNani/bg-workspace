# UP-001 · Brainstorming — Gestión de permisos: que el jefe inmediato pueda adjuntar el soporte después a un permiso de un empleado

> **Fecha:** 2026-11-11 · **Tamaño:** acotado · **Nace de:** `feature/unificar-permisos` (flutter/MobileBaguer)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «necesito qeu crees un mockup para el modulo de gestion de permisos, anteriromente unificamos el modulo de solicitud de permisos a la gestion de permisos cuando un usaurio tenga ambos modulos, ahora necesito que en el mock tener un diseño flujo para que el jefe inmediato el que tenga el permiso de PERMISO tenga tambien una vista seccion opcion para adjuntar soporte posterior a un permiso de un empleado.»
>
> — Arquitecto, chat de Claude Code, 2026-11-11. Invocado con `/iniciar UP-001 adjuntar soporte posterior en gestión de permisos`.

Antecedente: la unificación de Solicitud de permisos (`SOLI_PERM`) dentro de Gestión de permisos (`PERMISO`/`PERM_NOM`) se hizo fuera de REQ, en `flutter/MobileBaguer` rama local `feature/unificar-permisos`, sin commit al 2026-11-11.

## 2. Terreno verificado

Subagente, 2026-11-11 (rutas relativas a `repos/`):

- **Back externo.** `PermisosNomina/*` no está en ConnectionAPI ni en ApiBaguer. Flutter lo llama por `ApiType.extraCupo` = `apibaguer.azurewebsites.net/api/` (`flutter/MobileBaguer/lib/core/constants/api_configs.dart:113`). Ese código no está en el workspace: tablas, SP y regla jefe-empleado no se pueden ver.
- **Lista de Gestión.** Usa `GET PermisosNomina/AutorizacionesPendJefe?nitJefe=…` y muestra solo pendientes. No tiene pestañas; tiene un toggle «Mis pendientes» que solo ve gerencia. La tarjeta tiene «Ver soportes» (`permiso_card_widget.dart:633`), que lista con `GET PermisosNomina/Soportes?idPermiso=`. Hoy no se puede subir nada.
- **Entidad.** `PermisoNominaEntity` tiene `soporte` ("Si"/otro), `fechaSoporte`, `usuarioSoporte` y `tieneSoporte` (`permiso_nomina_entity.dart:19-21,101`). No existe un estado «soporte pendiente».
- **Al crear.** `RegistroNew` recibe `soporte` en base64 y `extensionSoporte`. Se admite foto de cámara o galería, o PDF de hasta 5 MB (`soporte_permiso_section.dart`). Es obligatorio cuando el motivo trae `soporte = true` (`MotivosVigentes` → `requiereSoporte`).
- **Línea de soporte (DTO legacy).** Trae `IdLinea, NombreArchivo, SoportePost, Aceptado, NotasRechazo, Usuario, Fecha` (`legacy/ApiBaguer/Models/InfoUsuarioPermisoContratoModel.cs:128`). Que haya varias líneas por permiso y el sentido de `SoportePost` no están verificados.
- **Legacy.** `POST PermisosNomina/asociarSoporte` solo sube la foto al blob `soportepermisos` y no recibe `idPermiso`. La app legacy no permite adjuntar a un permiso que ya existe.
- **Historial.** `GET PermisosNomina/estadisticas/{nit}/H` ya trae los permisos de un empleado; Solicitud lo usa en su panel de historial.
- **Contrato de la API externa** (`flutter/MobileBaguer/local_docs/solicitud_permisos/readme.md`, lo indicó el arquitecto). `POST PermisosNomina/AsociarSoporte` recibe `{idPermiso, descripcion, usuario, esPosterior, soporte(base64), extensionSoporte}` y responde `{isSuccess, result, message}`; la regla de negocio dice «para los jefes que adjuntan posterior». También están `AuditarSoporte {idPermiso, idLinea, aceptado, comentario, usuario}` (perfil auditor), `EliminarSoporte {idLinea, usuario}`, `GET Soportes` (listar) y `GET SoporteDocumento?archivo=` (ver). Según el readme, el historial `estadisticas/{nit}/H` agrega `Nit, RequiereSoporte` (pedido al registrar), `TareaSoporte` (soporte posterior) y `ValidaSoporte` (necesita auditoría). Ni el readme ni el modelo Flutter (`historial_permiso_model.dart`) muestran un `idPermiso` en el historial. Flutter no consume aún ninguno de estos cuatro endpoints.
- **Patrón análogo.** Contratos Inactivos en ConnectionAPI tiene `PUT actualizarsoporte` y `gestionarsoporte`, con base64 + extensión (`act_con_api_service.dart:123`).

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | Linaje: ¿nace de `dev` o de `feature/unificar-permisos`? | resuelta en D1 |
| 2 | Tamaño: ¿acotado o arquitectónico? | resuelta en D2 |
| 3 | ¿Hijo o REQ nuevo? | resuelta en D3 |
| 4 | ¿Quién construye el endpoint para adjuntar un soporte a un permiso que ya existe? Vive en la API externa | resuelta en D4 |
| 5 | ¿Dónde encuentra el jefe el permiso, si la lista solo muestra pendientes? | resuelta en D5 |
| 6 | ¿A qué permisos se les puede adjuntar soporte posterior? | resuelta en D7 |
| 7 | ¿Quién ve la opción: `PERMISO`, `PERM_NOM` o los dos? | resuelta en D6 |
| 8 | El historial no muestra `idPermiso` y `AsociarSoporte` lo necesita | resuelta en D8 (supuesto que se verifica en `/implementar`) |
| 9 | ¿El jefe puede eliminar o ver los soportes, y la auditoría entra? | resuelta en D9 |
| 10 | ¿Qué pide el formulario de adjuntar? | resuelta en D10 |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Nace de `feature/unificar-permisos` en `flutter/MobileBaguer`. Antes de implementar se hace commit de esa rama, y `feature/UP-001` sale de ella. Forman un tren con un solo PR | Toca la misma pantalla y el mockup ya muestra el botón «Solicitar permiso» | 2026-11-11 |
| D2 | Acotado | Flujo nuevo sobre un módulo que ya existe. Revisar si el back resulta necesario (incógnita 4) | 2026-11-11 |
| D3 | REQ nuevo en `docs/requirements/UP-001/` | No hay REQ padre de Gestión de permisos; la unificación se hizo fuera de REQ | 2026-11-11 |
| D4 | El back ya existe en la API externa: `POST PermisosNomina/AsociarSoporte` con `esPosterior = true`. UP-001 solo toca `flutter/MobileBaguer` | Lo indicó el arquitecto; contrato en `local_docs/solicitud_permisos/readme.md` | 2026-11-11 |
| D5 | En Gestión de permisos hay una sección «Soportes»: el jefe busca al empleado por NIT, ve su historial y adjunta el soporte al permiso que elija. La tarjeta de un permiso pendiente sin soporte también muestra «Adjuntar soporte» | Un permiso ya aprobado no está en la lista de pendientes | 2026-11-11 |
| D6 | Solo ve la opción quien tiene el submódulo `PERMISO` (jefe inmediato), no quien entra solo con `PERM_NOM` | Lo pidió el arquitecto | 2026-11-11 |
| D7 | En el historial, «Adjuntar soporte» aparece solo en los permisos con `TareaSoporte = sí`; la app no calcula la regla. En la tarjeta de un permiso pendiente, que viene de `AutorizacionesPendJefe` y no trae `TareaSoporte` verificado, aparece cuando el permiso no tiene soporte (`tieneSoporte = no`) | Lo decide la API, según el readme. En la tarjeta se usa el único campo que ya existe | 2026-11-11 |
| D8 | Supuesto: el historial `estadisticas/{nit}/H` devuelve `idPermiso` y las banderas de soporte. Se verifica con una llamada real en `/implementar`; si no vienen, se le piden a quien mantiene la API y la task queda bloqueada | Ni el readme ni el modelo Flutter lo muestran | 2026-11-11 |
| D9 | El jefe puede ver los soportes de un permiso (lista y documento), y eliminar los soportes posteriores que adjuntó él (`EliminarSoporte`). Si la API rechaza la eliminación, se muestra su mensaje. Auditar (`AuditarSoporte`) queda fuera: es del perfil auditor | Elegido por el arquitecto; regla más simple para eliminar | 2026-11-11 |
| D10 | El formulario pide un archivo (foto de cámara, foto de galería o PDF de hasta 5 MB, igual que en Solicitud) y una descripción opcional | Reutiliza la regla de adjuntos que ya existe | 2026-11-11 |
| D11 | Se entra a Soportes por pestañas «Por aprobar» y «Soportes» bajo la barra superior; el botón «Solicitar» se mantiene en las dos. Mockup `docs/mockups/UP-001-soporte-posterior.html`, variante A, aprobado | Es más visible que un ícono en la barra (variante B, descartada) | 2026-11-11 |
