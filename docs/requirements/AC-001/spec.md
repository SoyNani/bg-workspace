# AC-001: Activación de contratos: agregar un menú con Historial y Logs de inactivación, y mostrar Logs solo a quien tenga ACT_LOG

> **Repos:** `flutter/MobileBaguer` · **Autor:** arquitecto · **Fecha:** 2026-11-17 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/AC-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.
> Mockup aprobado: [`docs/mockups/AC-001-logs-inactivacion.html`](../../mockups/AC-001-logs-inactivacion.html) (variante A).

## 1. Resumen

RR. HH. no puede consultar desde la app qué contratos se inactivaron en un periodo. La API ya expone ese registro (`log-inactivaciones`, por rango de fechas), pero ninguna pantalla lo usa. Además, activación de contratos hoy solo tiene una salida secundaria, el ícono de reloj que abre el Historial, y no tiene dónde ubicar una segunda vista. No hay una cifra de uso medida: en el rango 01/10/2026 a 01/11/2026 el endpoint devolvió una lista vacía.

La solución cambia el reloj por el mismo menú desplegable de Gastos, con la opción Historial para todos los usuarios del módulo y la opción Logs solo para quien tenga asignado el permiso `ACT_LOG`. Logs abre una vista de solo lectura con los últimos 30 días, filtro de fechas y búsqueda, calcada del Historial. Así se reutiliza un patrón que el usuario ya conoce, el permiso se administra en el catálogo existente y la API no cambia.

## 2. Resultado esperado

- [ ] En Activación de Contratos, el ícono de reloj de la barra superior se cambia por un ícono ☰ que abre un menú desplegable sobre fondo borroso, igual que en Gastos.
- [ ] Todo usuario con acceso a Activación de Contratos ve en ese menú la opción «Historial», que abre el Historial de Activaciones de hoy.
- [ ] Solo el usuario que tiene asignado el permiso `ACT_LOG` ve además la opción «Logs».
- [ ] «Logs» abre la vista «Logs de inactivación» con los registros de los últimos 30 días, del más reciente al más antiguo.
- [ ] En la vista de Logs, el usuario cambia las fechas Desde y Hasta, recarga con ↻ y busca por NIT, nombre, código o centro sobre lo ya cargado, con el contador «{n} de {total} registros».
- [ ] Cada registro se muestra como una tarjeta de solo lectura con nombre, NIT, estado de gestión y la lista de inactivado, jefe, código, centro de costos, nómina, ingreso y fin de contrato.
- [ ] La vista de Logs muestra estados de carga, vacío («Sin registros en este periodo»), búsqueda sin resultados («Sin resultados») y error («No se pudo cargar» con «Reintentar»).

## 3. Criterios de aceptación

1. Dado un usuario con acceso a `ACT_CON` sin el permiso `ACT_LOG`, cuando toca ☰ en Activación de Contratos, entonces el menú muestra solo «Historial».
2. Dado un usuario con el permiso `ACT_LOG`, cuando toca ☰, entonces el menú muestra «Historial» y «Logs», en ese orden.
3. Con el menú abierto, el ícono es ✕. Tocar ✕ o tocar fuera de las opciones cierra el menú sin navegar.
4. Cuando el usuario toca «Historial», se abre el Historial de Activaciones existente, sin cambios en su contenido.
5. Dado hoy 17/11/2026, cuando el usuario abre «Logs», entonces los filtros muestran Desde 18/10/2026 y Hasta 17/11/2026, y la app consulta `log-inactivaciones` con `fechaDesde=2026-10-18` y `fechaHasta=2026-11-17`.
6. El selector Desde no permite fechas posteriores a Hasta, y el selector Hasta no permite fechas posteriores a hoy ni anteriores a Desde. Cambiar una fecha vuelve a consultar.
7. Dados 3 registros cargados, cuando el usuario escribe «ROJAS», entonces el contador dice «1 de 3 registros» y la búsqueda no consulta la API. Con «ZULUAGA», el contador dice «0 de 3 registros» y aparece «Sin resultados».
8. Dado un registro con `nit` 1036452871, `centro` 1203 y `nombreCentro` «CEDI MEDELLÍN», la tarjeta muestra «NIT 1.036.452.871» y «Centro de costos: 1203 - CEDI MEDELLÍN». `fechaInactivo` se muestra como «dd/MM/yyyy  HH:mm». Ingreso y fin de contrato se muestran como «dd/MM/yyyy».
9. La etiqueta de estado de gestión muestra el texto de `estadoGestion` tal como llega, siempre en el azul de acento. Si viene vacío, la etiqueta no se muestra.
10. Si el endpoint responde con un error (400, 401, límite de solicitudes o sin red), la vista muestra «No se pudo cargar», el mensaje y «Reintentar», que repite la consulta con las mismas fechas.
11. Tocar una tarjeta no hace nada.

## 4. Alcance

**Incluido:** el menú desplegable de Activación de Contratos, la vista «Logs de inactivación» y la validación de `ACT_LOG` en la app.
**Excluido:** validar `ACT_LOG` en la API (la API es transparente, D8); un componente de menú compartido con Gastos (no agrandar el REQ); pantalla de detalle del log (solo lectura, D7); filtro por estado (valores desconocidos); alta de `ACT_LOG` en la base (la hace el arquitecto, D9); app legacy (no tiene el módulo).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Nace de `dev` en `flutter/MobileBaguer`; `ConnectionAPI` no cambia de código | Un solo repo y una sola rama |
| D2 | Tamaño acotado | Plan corto |
| D3 | REQ nuevo, no hijo | Spec completa, sin padre |
| D4 | `ACT_LOG` es un permiso del submódulo `ACT_CON` (módulo `RH`); corregido en el ajuste post-entrega del 2026-11-17, antes decía submódulo | La opción Logs se muestra según los permisos de `RH → ACT_CON` que ya trae la sesión |
| D5 | Revisada por D11 | — |
| D6 | Logs abre con los últimos 30 días, con filtro Desde/Hasta igual al Historial y búsqueda local | Mismo patrón de selectores y búsqueda del Historial. Por el mockup aprobado, la búsqueda también cubre el centro |
| D7 | Tarjetas de solo lectura, sin detalle | Sin navegación al tocar |
| D8 | Solo la app valida `ACT_LOG` | Sin cambios en `ConnectionAPI` |
| D9 | El arquitecto da de alta `ACT_LOG` y lo asigna | Sin `migracion.sql` |
| D10 | Textos: «Logs» en el menú y «Logs de inactivación» como título | Literales de la UI |
| D11 | Menú igual al de Gastos: ☰ verde lima en la barra, que pasa a ✕, con las opciones arriba a la derecha sobre fondo borroso | Widget de menú propio del módulo, copiado del patrón de Gastos, sin tocar Gastos |
| D12 | Etiqueta de estado con el texto tal cual, en azul de acento | Sin mapa de colores por valor |
| D13 | Tarjeta: nombre, NIT con etiqueta, y una lista alineada a la izquierda de ícono + texto, sin cajas | Calca la tarjeta del Historial salvo las cajas de código y centro |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET api/ContratosInactivos/log-inactivaciones?fechaDesde=yyyy-MM-dd&fechaHasta=yyyy-MM-dd` | `flutter/ConnectionAPI` | Sin cambio; la app lo consume por primera vez. Las dos fechas son obligatorias, `hasta >= desde` (si no, 400), incluye los dos días y ordena del más reciente al más antiguo |
| Respuesta `[{ nit, codigo, nombres, nomina, centro, nombreCentro, fechaInactivo, fechaFinContratoReal, nombreJefe, fechaIngreso, estadoGestion }]` | `flutter/ConnectionAPI` | Sin cambio. `estadoGestion` puede venir nulo |
| Permiso `ACT_LOG` del submódulo `ACT_CON`, módulo `RH` | base compartida | Nuevo; lo crea y asigna el arquitecto (OPS-AC-001-1, hecho) |
| Menú de Activación de Contratos y vista «Logs de inactivación» | `flutter/MobileBaguer` | Nuevo; el reloj de la barra se reemplaza |

## 7. Despliegue

**Linaje:** `feature/AC-001` nace de `dev` porque el endpoint ya está en `origin/dev` de `ConnectionAPI` y ninguna rama sin mergear toca RR. HH. Tren: —.
**SQL / DDL:** Sin SQL en el REQ.
**Pre-requisitos operativos:** OPS-AC-001-1: dar de alta el permiso `ACT_LOG` bajo `ACT_CON` y asignarlo a los usuarios que verán los logs, antes de publicar la app. Si falta, nadie ve «Logs» y el resto funciona igual.
**Orden de deploy entre repos:** solo `flutter/MobileBaguer`. `ConnectionAPI` ya está desplegado con el endpoint.

## 8. Dependencias y deuda

- **Depende de:** OPS-AC-001-1 para que la opción Logs sea visible.
- **Toca lo mismo que:** ningún REQ vivo toca activación de contratos.
- **Deuda documentada:** la API no valida `ACT_LOG` y cualquier usuario autenticado puede consultar el endpoint directamente (D8). El menú copia el patrón de Gastos en lugar de compartir un componente, como ya pasa con el de sugeridos de CEDI. Los valores de `estadoGestion` no están documentados.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-17 |
| Plan | aprobado, 2026-11-17 (T1–T2) |
| Implementación | T1–T2 [x], 2026-11-17, `feature/AC-001` @ 0b400e82; ajuste post-entrega @ d5146411 |
| Auditoría | APPROVED, 2026-11-17 |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
| [AC-001-1](../AC-001-1/spec.md) | 2026-11-18 | «En la vista de Logs, el usuario cambia las fechas Desde y Hasta…»: agrega el filtro por estado de gestión |
