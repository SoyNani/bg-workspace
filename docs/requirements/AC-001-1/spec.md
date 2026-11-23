# AC-001-1: Logs de inactivación: filtrar por estado de gestión

> **Proyecto:** `flutter/MobileBaguer` · **Autor:** arquitecto · **Fecha:** 2026-11-18 · **Estado:** aprobada
> **Padre:** [`AC-001`](../AC-001/spec.md) — Activación de contratos: agregar un menú con Historial y Logs de inactivación · aún en `feature/AC-001`
> **Tracker:** subtarea de AC-001 · **Rama:** `feature/AC-001-1` sobre `feature/AC-001`
> Hereda las decisiones del padre (spec §5) salvo lo que este documento modifica. Justificación de cada D#: [`brainstorming.md`](brainstorming.md).
> Mockup aprobado: [`docs/mockups/AC-001-1-filtro-estado-gestion.html`](../../mockups/AC-001-1-filtro-estado-gestion.html) (variante A).

## 1. Por qué

En la vista «Logs de inactivación», RR. HH. ve juntos los contratos que siguen sin gestión y los que ya se gestionaron por el ERP o por la app. Para encontrar los pendientes tiene que recorrer todas las tarjetas. El padre dejó por fuera el filtro por estado porque los valores no estaban claros. Ahora el arquitecto los fija: Sin gestión, ERP y APP.

## 2. Cambios respecto del padre

### Agregado
- [ ] A la derecha del buscador de «Logs de inactivación» hay un ícono de filtro que abre la hoja «Estado de gestión», con las opciones Todos, Sin gestión, ERP y APP y el número de registros de cada una.
- [ ] El usuario elige un solo estado. La hoja se cierra y la lista muestra solo los registros de ese estado. Tocar fuera de la hoja la cierra sin cambiar el filtro.
- [ ] Con un estado distinto de Todos, el ícono de filtro se ve verde lima con un punto.

### Modificado
| Bullet del padre (literal) | Queda así |
|---|---|
| «En la vista de Logs, el usuario cambia las fechas Desde y Hasta, recarga con ↻ y busca por NIT, nombre, código o centro sobre lo ya cargado, con el contador «{n} de {total} registros».» | «En la vista de Logs, el usuario cambia las fechas Desde y Hasta, recarga con ↻, busca por NIT, nombre, código o centro y filtra por estado de gestión sobre lo ya cargado. El contador «{n} de {total} registros» aplica la búsqueda y el estado a la vez.» |

### Eliminado
Nada.

## 3. Criterios de aceptación del cambio

1. Al abrir «Logs de inactivación», el filtro está en Todos y el ícono de filtro no tiene punto.
2. Dados 6 registros cargados (3 con `estadoGestion` nulo o vacío, 2 «ERP» y 1 «APP»), cuando el usuario toca el ícono de filtro, entonces la hoja «Estado de gestión» muestra, en este orden, Todos 6, Sin gestión 3, ERP 2 y APP 1, con Todos marcado.
3. Con esos 6 registros, cuando el usuario elige «ERP», la hoja se cierra, quedan 2 tarjetas, el contador dice «2 de 6 registros» y el ícono queda verde lima con un punto.
4. «Sin gestión» incluye los registros con `estadoGestion` nulo, vacío o solo con espacios. «ERP» y «APP» se comparan sin distinguir mayúsculas ni espacios al inicio y al final, así que « erp » cuenta como ERP.
5. Un registro con un `estadoGestion` distinto de ERP o APP, por ejemplo «G», solo aparece en Todos y no suma en ninguna otra opción.
6. Con «ERP» elegido, cuando el usuario escribe «CEDI» en el buscador y ningún registro ERP es de ese centro, el contador dice «0 de 6 registros» y aparece «Sin resultados». Los números de la hoja no cambian con la búsqueda.
7. Con «ERP» elegido, tocar fuera de la hoja la cierra y el filtro sigue en ERP.
8. Con «APP» elegido, cuando el usuario cambia Desde o Hasta, o toca ↻, la app vuelve a consultar y aplica APP a los registros nuevos.
9. Mientras carga, sin registros en el periodo o con error, el ícono de filtro se ve apagado y no abre la hoja.
10. Elegir un estado no consulta la API.

## 4. Modelo de datos y contratos (solo lo que cambia)

Sin cambios de datos ni contratos. El filtro trabaja sobre la respuesta de `log-inactivaciones` que ya se carga. Los literales que devuelve el SP en `estadoGestion` no están documentados (§6, dependencia).

**Decisiones de este hijo** (detalle en `brainstorming.md` §4):

| # | Decisión |
|---|---|
| D1 | REQ hijo, acotado, nace de `feature/AC-001` |
| D2 | Selección única, con Todos por defecto |
| D3 | Opciones fijas: Todos, Sin gestión, ERP y APP. Nulo o vacío cuenta como Sin gestión y un valor desconocido solo aparece en Todos |
| D4 | Cada opción muestra cuántos registros tiene en lo cargado, sin aplicar la búsqueda |
| D5 | El estado elegido se mantiene al recargar y se combina con la búsqueda en el contador |
| D6 | Revisada por D8 |
| D7 | Sin entrada de glosario para los estados |
| D8 | Ícono a la derecha del buscador que abre la hoja «Estado de gestión»; con un filtro activo, el ícono va verde lima con un punto |

## 5. Cambios en código (por repo)

| Repo | Archivo | Propósito |
|---|---|---|
| `flutter/MobileBaguer` | Vista «Logs de inactivación» | Ícono de filtro junto al buscador, hoja «Estado de gestión» y filtro local combinado con la búsqueda |

## 6. Despliegue

**Linaje de ramas:** `feature/AC-001-1` nace de `feature/AC-001` porque el padre no está en `dev` ni en `main` (verificado con `merge-base` el 2026-11-18, `origin/feature/AC-001` @ `47240103`).
Sin SQL. Se despliega con el padre o después de él, nunca antes.
**Dependencia:** los literales exactos de `estadoGestion` en el SP `APP_GetLogInactivacionesByFecha` no se pudieron confirmar porque su texto no está en el repo. D3 tolera mayúsculas, espacios y nulos. Si el SP devuelve otro texto para ERP o APP, esos registros solo se verán en Todos.

## 7. Estado de implementación

| Ítem | Estado |
|---|---|
| Rama | `feature/AC-001-1` @ bbf83e7e, pusheada |
| Auditoría | APPROVED, 2026-11-18 (R6 pasa a /qa) |
| Registrado en el padre (§Cambios posteriores) | sí, 2026-11-18 |
