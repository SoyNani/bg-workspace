# UP-001: Gestión de permisos: que el jefe inmediato pueda adjuntar el soporte después a un permiso de un empleado

> **Repos:** `flutter/MobileBaguer` · **Autor:** arquitecto (Laura Lopez) · **Fecha:** 2026-11-11 · **Estado:** aprobada
> **Nace de:** `feature/unificar-permisos` · **Rama:** `feature/UP-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.

## 1. Resumen

Cuando un empleado pide un permiso cuyo motivo exige soporte (cita médica, cita con especialista, citaciones judiciales), el documento muchas veces llega días después: la constancia de la cita se entrega al volver. Hoy la app Flutter no permite adjuntar un soporte a un permiso que ya existe. Gestión de permisos solo lista los pendientes de aprobar y su botón «Ver soportes» solo consulta. La app legacy tampoco lo permite. El permiso queda sin respaldo en la app o se gestiona por fuera. La API externa de permisos ya marca qué permisos esperan soporte posterior; cuántos hay hoy no se pudo medir desde el workspace (ver §8).

La solución agrega, dentro de Gestión de permisos y solo para el jefe inmediato (submódulo `PERMISO`), una pestaña «Soportes». Ahí el jefe busca al empleado por NIT, ve su historial de permisos y adjunta el soporte a los que el sistema marca como pendientes. También puede ver los soportes de un permiso y eliminar los que él adjuntó. La tarjeta de un permiso pendiente sin soporte ofrece el mismo «Adjuntar soporte». Se usa el endpoint que ya existe en la API externa, así que UP-001 solo toca la app.

## 2. Resultado esperado

- [ ] El jefe inmediato ve en Gestión de permisos las pestañas «Por aprobar» y «Soportes»; quien entra solo con `PERM_NOM` ve la pantalla como hoy, sin pestañas.
- [ ] En «Soportes», el jefe busca a un empleado por NIT y ve su tarjeta y su historial de permisos de los últimos 15 días, con estado, fechas y estado del soporte.
- [ ] Los permisos que esperan soporte posterior muestran «Falta soporte» y el botón «Adjuntar soporte»; los que ya tienen soporte muestran «Con soporte» y «Ver soportes».
- [ ] El jefe adjunta un soporte (foto de cámara, foto de galería o PDF de hasta 5 MB, con descripción opcional), lo confirma y el permiso pasa a «Soporte enviado».
- [ ] En la lista «Por aprobar», la tarjeta de un permiso sin soporte muestra «Adjuntar soporte», que abre la misma hoja de adjuntar.
- [ ] En «Ver soportes», el jefe ve los soportes del permiso y elimina, con confirmación, los soportes posteriores que adjuntó él.

## 3. Criterios de aceptación

1. Dado un usuario con el submódulo `PERMISO`, cuando abre Gestión de permisos, entonces ve las pestañas «Por aprobar» y «Soportes», y el botón «Solicitar» en las dos.
2. Dado un usuario solo con `PERM_NOM`, cuando abre Gestión de permisos, entonces no ve la pestaña «Soportes» ni el botón «Adjuntar soporte» en ninguna tarjeta.
3. Dado el jefe en «Soportes», cuando busca el NIT 1036654321 de un empleado activo, entonces ve la tarjeta del empleado y su historial; con un NIT que no existe, ve «No encontramos un empleado activo con ese NIT.»; si el empleado no tiene permisos, ve «Este empleado no tiene permisos registrados en los últimos 15 días.»
4. Dado un permiso del historial que el sistema marca con soporte posterior pendiente (CITA MEDICA del 05/11/2026), entonces muestra «Falta soporte» y «Adjuntar soporte». Uno que el sistema no marca (CAPACITACIÓN LABORAL) no muestra ninguno de los dos.
5. Dada la hoja «Adjuntar soporte» sin archivo, entonces el botón «Adjuntar soporte» está deshabilitado. Si el jefe elige un PDF de más de 5 MB, ve «El PDF no puede superar los 5 MB.» y el archivo no queda elegido.
6. Dado un archivo elegido, cuando el jefe toca «Adjuntar soporte», entonces ve la hoja «Confirmar soporte» con empleado, permiso, fecha, horario, soporte y descripción. Al tocar «Confirmar», el soporte se envía como posterior, con el usuario del jefe.
7. Cuando el envío responde con éxito, entonces sale el aviso «El soporte quedó adjunto al permiso de …» y el permiso muestra «Soporte enviado» y «Ver soportes». Cuando responde con error, sale el aviso de error con el mensaje del sistema y la hoja conserva el archivo y la descripción.
8. Dado un permiso pendiente en «Por aprobar» que no tiene soporte, entonces su tarjeta muestra «Adjuntar soporte» junto a «Ver soportes»; si ya tiene soporte, solo muestra «Ver soportes».
9. Dado «Ver soportes» de un permiso, entonces cada soporte que el jefe adjuntó como posterior muestra «Eliminar», y los demás no. Al confirmar «Eliminar», el soporte desaparece de la lista y sale «El soporte fue eliminado.»; si el sistema lo rechaza, sale su mensaje y el soporte sigue en la lista.

## 4. Alcance

**Incluido:** pestañas en Gestión de permisos para el jefe inmediato, pestaña «Soportes» con búsqueda por NIT e historial, hoja para adjuntar con confirmación, «Adjuntar soporte» en la tarjeta pendiente, eliminar los soportes posteriores propios desde «Ver soportes».
**Excluido:** aceptar o rechazar soportes (es del perfil auditor), cambios en la API externa (el endpoint ya existe), la app legacy (no se migra este flujo), el visor de imagen y PDF (ya existe, no cambia).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Nace de `feature/unificar-permisos` en `flutter/MobileBaguer`, que recibe commit antes de implementar; forman un tren con un solo PR | `feature/UP-001` sale de esa rama; la regla de módulos unificados y el botón «Solicitar» se dan por hechos |
| D2 | Acotado | Spec corta; solo front |
| D3 | REQ nuevo | Sin padre ni fila de cambios posteriores |
| D4 | El back ya existe en la API externa (`AsociarSoporte` con `esPosterior = true`); UP-001 solo toca la app | Nuevo consumo del servicio de permisos por la API externa; sin SQL |
| D5 | Sección «Soportes» con búsqueda por NIT e historial, más «Adjuntar soporte» en la tarjeta pendiente sin soporte | Reutiliza el buscador por NIT y el historial de Solicitud de permisos |
| D6 | Solo el submódulo `PERMISO` ve la opción | Condición de visibilidad por submódulo del usuario en sesión |
| D7 | En el historial manda la marca de soporte posterior de la API; en la tarjeta pendiente, que el permiso no tenga soporte | El modelo del historial lee las banderas de soporte; la tarjeta usa el indicador de soporte que ya tiene |
| D8 | Supuesto: el historial trae `idPermiso` y las banderas de soporte; se verifica con una llamada real al implementar | Primera verificación del plan; si falla, la task de historial queda bloqueada |
| D9 | Ver soportes y eliminar los posteriores propios; auditar queda fuera | «Eliminar» visible si la línea es posterior y su usuario es el de la sesión; el mensaje de la API se muestra tal cual |
| D10 | Archivo (foto o PDF de hasta 5 MB) y descripción opcional | Reutiliza el selector de adjuntos de Solicitud |
| D11 | Pestañas «Por aprobar» y «Soportes» (mockup variante A, aprobado) | La pantalla de Gestión gana pestañas solo para el jefe |

## 6. Contratos

Todos los endpoints viven en la API externa de permisos (`apibaguer.azurewebsites.net`, la misma que ya usa Gestión de permisos), según el contrato documentado en el repo (brainstorming §2). Ninguno se crea ni cambia en UP-001.

| Qué | Repo | Cambio |
|---|---|---|
| `GET PermisosNomina/estadisticas/{nit}/H` | flutter/MobileBaguer | modificado (consumo): además de los campos actuales, lee `idPermiso`, `requiereSoporte`, `tareaSoporte` (soporte posterior pendiente) y `validaSoporte` |
| `POST PermisosNomina/AsociarSoporte` | flutter/MobileBaguer | nuevo consumo: `{idPermiso, descripcion, usuario, esPosterior: true, soporte (base64), extensionSoporte}` → `{isSuccess, result, message}` |
| `GET PermisosNomina/Soportes?idPermiso=` | flutter/MobileBaguer | modificado (consumo): además lee `idLinea`, `soportePost` y `usuario` de cada soporte para decidir «Eliminar» |
| `POST PermisosNomina/EliminarSoporte` | flutter/MobileBaguer | nuevo consumo: `{idLinea, usuario}` → `{isSuccess, result, message}` |
| Búsqueda de empleado por NIT | flutter/MobileBaguer | sin cambio: la misma de Solicitud de permisos |
| Submódulo `PERMISO` | flutter/MobileBaguer | sin cambio en datos: condiciona la pestaña «Soportes» y el botón «Adjuntar soporte» |

## 7. Despliegue

**Linaje:** `feature/UP-001` nace de `feature/unificar-permisos` porque toca la misma pantalla y da por hechos la unificación de Solicitud y el botón «Solicitar» (D1). Tren: `feature/unificar-permisos` → `feature/UP-001`, un solo PR hacia `dev`.
**SQL / DDL:** Sin SQL.
**Pre-requisitos operativos:** OPS-UP-001-1: hacer commit y push de `feature/unificar-permisos` antes de `/implementar`.
**Orden de deploy entre repos:** un solo repo. La API externa ya expone los endpoints.

## 8. Dependencias y deuda

- **Depende de:** `feature/unificar-permisos` (hoy sin commit). Además, que el historial devuelva `idPermiso` y las banderas de soporte (D8): si no los trae, se le piden a quien mantiene la API externa y la parte de historial queda bloqueada.
- **Toca lo mismo que:** `feature/unificar-permisos`, que va primero (es la base).
- **Deuda documentada:** la API externa no está en el workspace: sus tablas, procedimientos y la regla jefe-empleado no se pueden verificar desde aquí. No se pudo medir cuántos permisos esperan soporte posterior hoy. Que `soportePost` y `usuario` vengan en `Soportes` está inferido del modelo legacy y se verifica al implementar.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-11 |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
