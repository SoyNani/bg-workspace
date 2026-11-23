# SR-001: Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter

> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-09 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/SR-001` · **Roadmap:** `docs/proyectos/SR-pcc-showroom/roadmap.md`
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite. Mapa del módulo legacy: `docs/contexto/PCC_COR.md`.

## 1. Resumen

Hoy la consulta de proyectos de producción en etapa de corte solo existe en la app legacy, en el menú ShowRoom, ícono «PCC Corte». Quien usa MobileBaguer no la tiene y para consultarla tiene que volver a la app vieja. La consulta muestra los proyectos abiertos en corte y los cerrados en un rango de fechas, con sus unidades a cortar y los días que llevan en corte.

La solución lleva la misma consulta a MobileBaguer como submódulo «PCC Corte» del módulo Producto (código `PCC_COR`). ConnectionAPI expone dos consultas que llaman a los mismos procedimientos que usa legacy, sin modificarlos. Así las dos apps muestran los mismos datos mientras conviven, y legacy no corre riesgo (ADR-001).

## 2. Resultado esperado

- [ ] En Producto aparece el submódulo «PCC Corte» para los usuarios que lo tienen asignado.
- [ ] Al entrar, la pantalla muestra la pestaña «Abiertos» con los proyectos abiertos en corte y el título «Proyectos abiertos en corte (N)».
- [ ] En la pestaña «Cerrados» aparecen «Fecha inicial» y «Fecha final» (por defecto hoy y hoy + 30) y el botón «Consultar», que lista los proyectos cerrados en corte del rango con el título «Proyectos cerrados en corte (N)».
- [ ] Cada tarjeta muestra Descripción, Número de proyecto, Referencia, Unidades a cortar, Días en corte, Marca, Género y Tipo de prenda, sin acciones.
- [ ] Si la fecha inicial es mayor que la final, la app muestra «La fecha desde no puede ser mayor a la fecha hasta.» y no consulta.
- [ ] La pantalla muestra estados de carga, vacío («No hay proyectos en corte», con (0) en el título) y error con el mensaje del servidor y el botón «Reintentar».

## 3. Criterios de aceptación

1. Dado un usuario con `PCC_COR` asignado, cuando abre Producto, entonces ve «PCC Corte». Sin la asignación, no lo ve.
2. Dado que se abre la pantalla, cuando termina la carga, entonces la pestaña «Abiertos» está activa y las tarjetas y el N del título coinciden con lo que legacy muestra en el mismo momento con el botón «Proyectos Abiertos en Corte».
3. Dado el rango 01/10/2026 a 31/10/2026 en «Cerrados», cuando se toca «Consultar», entonces las tarjetas y el N coinciden con lo que legacy muestra para ese mismo rango.
4. Dado que se entra a «Cerrados» el 09/11/2026, entonces las fechas por defecto son 09/11/2026 y 09/12/2026, y el selector deja escoger una fecha posterior a hoy.
5. Dado fecha inicial 15/11/2026 y fecha final 10/11/2026, cuando se toca «Consultar», entonces aparece «La fecha desde no puede ser mayor a la fecha hasta.» y no se hace ninguna llamada.
6. Dado que el servidor devuelve una lista vacía, entonces el título muestra (0) y la vista vacía dice «No hay proyectos en corte».
7. Dado que la consulta falla, entonces se ve el mensaje del error con «Reintentar», y al tocarlo se repite la misma consulta.
8. Dado que el N del título viene del total que calcula el servidor (`Cantidad` del primer registro), cuando ese total difiere del número de tarjetas, entonces el título muestra el total del servidor.

## 4. Alcance

**Incluido:** dos consultas en ConnectionAPI (abiertos y cerrados) sobre los procedimientos existentes; el submódulo «PCC Corte» en MobileBaguer, en capas domain, data y presentation; su registro en el menú de Producto, la ruta y la inyección de dependencias; el ajuste del selector de fecha para permitir fechas futuras en esta pantalla.
**Excluido:**
- Cambios en `legacy/App` y `legacy/ApiBaguer`: siguen vivas.
- Modificar los procedimientos: ADR-001.
- SQL de alta del submódulo: lo hace el arquitecto (D8).
- PCC Op por Cerrar: es SR-002.
- Tocar la tarjeta para ver detalle: no existe en legacy.
- Validar el permiso en el backend: D7.

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Se reusan `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado` sin modificarlos | Repositorio Dapper con `CommandType.StoredProcedure` sobre los SP existentes; no hay SQL nuevo |
| D2 | El submódulo vive en Producto con el código `PCC_COR` | Entrada en el mapa de rutas de submódulos de Producto en Flutter; acciones en `ProductoController` |
| D3 | Misma lógica con la interfaz de MobileBaguer, sin funciones nuevas | Nada de lógica de negocio en el cliente más allá de la validación de fechas |
| D4 | Selector Abiertos / Cerrados; Abiertos carga al entrar; las fechas y «Consultar» solo en Cerrados | Un Bloc o Cubit con la pestaña activa y la consulta de abiertos al iniciar |
| D5 | El rango por defecto de Cerrados es de hoy a hoy + 30 | Valores iniciales del estado |
| D6 | El total del título es el `Cantidad` del primer registro; con la lista vacía, (0) y «No hay proyectos en corte» | La respuesta expone el total aparte de los ítems; el cliente no cuenta filas |
| D7 | Solo `[Authorize]`, sin `IValidadorPermisos` | Igual que el resto de `ProductoController` |
| D8 | Sin SQL en el REQ; el arquitecto da de alta y asigna `PCC_COR` a mano | Prerrequisito operativo OPS-SR-001-1 |
| D9 | `feature/SR-001` nace de `dev` en los dos repos | Worktrees desde `origin/dev` |
| D10 | Los campos de la tarjeta son texto; solo `Cantidad` es entero | Entidad y DTO con `string`, salvo `Cantidad` como `int` |
| D11 | Dos GET en `ProductoController`: abiertos sin parámetros y cerrados con `desde` y `hasta` en la URL | Estructura de la skill `dotnet-sp-endpoint`: Entity, Interface, DTO, Query, Handler, Validator, repositorio y acción |
| D12 | Fechas en formato dd/MM/yyyy | Mismo formato que el selector de Más vendido |
| D13 | El selector de fecha permite fechas futuras en esta pantalla | Parámetro de fecha máxima en el selector, o uno propio del submódulo; lo decide el plan |
| D14 | El mockup `docs/mockups/SR-001-pcc-corte.html` es el contrato visual | Tarjeta, pestañas y estados según el mockup |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET api/producto/pcc-corte/abiertos` | `flutter/ConnectionAPI` | nuevo. Llama a `APP_SRPCCCorte` sin parámetros |
| `GET api/producto/pcc-corte/cerrados?desde=yyyy-MM-dd&hasta=yyyy-MM-dd` | `flutter/ConnectionAPI` | nuevo. Llama a `APP_SRPCCCorteCerrado(fechaInicio, fechaFin)`. El validador exige las dos fechas y que `desde ≤ hasta` |
| Submódulo `PCC_COR` bajo Producto | BD compartida | alta manual del arquitecto (OPS-SR-001-1) |
| Pantalla «PCC Corte» | `flutter/MobileBaguer` | nueva. Consume los dos GET |

Forma de la respuesta de los dos GET, con el envoltorio de respuesta que use `ProductoController`:

```json
{
  "total": 12,
  "items": [
    { "numeroProyecto": "24581", "referencia": "10234-AZ", "descripcion": "Jean slim tiro alto",
      "unidadesCortar": "1250", "diasEnCorte": "3", "marca": "Baguer", "genero": "Mujer", "tipoPrenda": "Jean" }
  ],
  "mensaje": null
}
```

`total` es el `Cantidad` del primer registro, o 0 si no hay registros.

## 7. Despliegue

**Linaje:** `feature/SR-001` nace de `dev` en ConnectionAPI y en MobileBaguer porque no depende de nada sin desplegar. Tren: SR-001 → SR-002; un solo PR por repo y un solo deploy cuando SR-002 pase `/qa`.
**SQL / DDL:** sin SQL. Los SP ya están publicados en la BD compartida.
**Pre-requisitos operativos:**
- OPS-SR-001-1: el arquitecto crea el submódulo `PCC_COR` bajo Producto y lo asigna a los usuarios.
- OPS-SR-001-2: antes de implementar, confirmar con `sp_helptext` que existen `APP_SRPCCCorte` y `APP_SRPCCCorteCerrado` en la base que usa ConnectionAPI, y sus columnas. El agente no tiene acceso a datos.

**Orden de deploy entre repos:** primero ConnectionAPI, luego MobileBaguer.

## 8. Dependencias y deuda

- **Depende de:** nada sin desplegar.
- **Toca lo mismo que:** SR-002 (`ProductoController`, registro de submódulos, rutas e inyección de dependencias). SR-002 nace de SR-001, así que va después.
- **Deuda documentada:**
  - El rango por defecto mira al futuro (D5), como en legacy.
  - Los números llegan como texto desde el SP (D10).
  - El backend no valida el permiso (D7).
  - Ni ConnectionAPI ni Producto en Flutter tienen pruebas automáticas.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-09 |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
