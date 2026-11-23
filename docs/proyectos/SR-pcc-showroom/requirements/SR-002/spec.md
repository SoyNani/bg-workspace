# SR-002: Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter

> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-09 · **Estado:** aprobada
> **Nace de:** `feature/SR-001` · **Rama:** `feature/SR-002` · **Roadmap:** `docs/proyectos/SR-pcc-showroom/roadmap.md`
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite. Mapa del módulo legacy: `docs/contexto/PCCO.md`.

## 1. Resumen

Hoy la consulta de órdenes de producción pendientes de cierre solo está en la app legacy, en el menú ShowRoom, ícono «PCC Op por Cerrar». La pantalla tiene filtros de fechas, marca, género y prenda. Con ellos abre en un WebView una página web de ApiBaguer, y esa página no pide token. La página muestra un resumen por marca y tipo de prenda y una tarjeta por OP con foto, costos y fecha de cierre. Quien usa MobileBaguer no tiene esta consulta y tiene que volver a la app vieja.

La solución lleva la misma consulta a MobileBaguer como submódulo «PCC Op por Cerrar» del módulo Producto, con el código `PCC_OPC`. Se dibuja nativa, como ya se hizo con Cierres OP. ConnectionAPI expone una consulta que devuelve el resumen y las OP en una sola respuesta. Esa consulta llama a los mismos dos procedimientos que usa legacy, sin modificarlos. Así las dos apps muestran los mismos datos, legacy no corre riesgo (ADR-001) y la consulta queda protegida por token.

## 2. Resultado esperado

- [ ] En Producto aparece el submódulo «PCC Op por Cerrar» para los usuarios que lo tienen asignado.
- [ ] La pantalla muestra los filtros «Fecha inicial» y «Fecha final» (por defecto hoy − 1 año y hoy), «Marca», «Género» y «Tipo de prenda» (por defecto «Todas», con búsqueda) y el botón «Consultar». Antes de consultar se ve un estado inicial.
- [ ] Al tocar «Consultar», los filtros se pliegan en una barra «N OP encontradas» con el botón «Filtros», que los vuelve a abrir.
- [ ] La pestaña «OP» muestra una tarjeta por OP con Foto, Costo OP, Presu OP, Programadas, Fecha cierre, Prórroga, Marca y nombre de la referencia, sin acciones.
- [ ] La pestaña «Resumen» muestra la tabla con Marca, Tipo prenda, Unid. prod. y Ref., sin totales.
- [ ] Si la fecha inicial es mayor que la final, la app muestra «La fecha inicial no debe ser menor.» y no consulta.
- [ ] La pantalla muestra los estados de carga, vacío («No hay OP por cerrar») y error, este con el mensaje del servidor y el botón «Reintentar».

## 3. Criterios de aceptación

1. Dado un usuario con `PCC_OPC` asignado, cuando abre Producto, entonces ve «PCC Op por Cerrar». Sin la asignación, no lo ve.
2. Dado que se abre la pantalla el 09/11/2026, entonces las fechas son 09/11/2025 y 09/11/2026, los tres selectores dicen «Todas», no se hace ninguna consulta y el selector de fecha no deja escoger una fecha posterior a hoy.
3. Dado el rango 01/10/2026 a 31/10/2026 con todos los selectores en «Todas», cuando se toca «Consultar», entonces las tarjetas de «OP» y las filas de «Resumen» coinciden con lo que legacy muestra para el mismo rango y filtros.
4. Dado «Marca» = Baguer y lo demás en «Todas», cuando se consulta, entonces ConnectionAPI pasa `**TODAS**` en género y tipo de prenda, y el resultado coincide con legacy filtrando por Baguer.
5. Dado fecha inicial 15/11/2026 y fecha final 10/11/2026, cuando se toca «Consultar», entonces aparece «La fecha inicial no debe ser menor.» y no se hace ninguna llamada.
6. Dada una consulta que trae 14 OP, entonces la barra plegada dice «14 OP encontradas», y al tocar «Filtros» los filtros vuelven a aparecer con los valores usados.
7. Dada una OP sin foto, entonces la tarjeta muestra un marcador en lugar de la imagen. Dada una OP con CostoCierre 18450000, entonces «Costo OP» muestra «$ 18.450.000».
8. Dado que el servidor devuelve listas vacías, entonces se ve «No hay OP por cerrar».
9. Dado que la consulta falla, entonces se ve el mensaje del error con «Reintentar», y al tocarlo se repite la misma consulta con los mismos filtros.
10. Dada una llamada sin token al endpoint, entonces responde 401.

## 4. Alcance

**Incluido:**
- Una consulta en ConnectionAPI sobre los dos procedimientos existentes, con la traducción de «Todas» al literal del procedimiento.
- El submódulo «PCC Op por Cerrar» en MobileBaguer, en capas domain, data y presentation, con su registro en el menú de Producto, la ruta y la inyección de dependencias.
- El reuso de las consultas existentes de marcas, géneros y tipos de prenda.
- Los ajustes que pide el mockup en componentes compartidos: el selector con búsqueda reutilizable y el título configurable en la vista de error.

**Excluido:**
- Cambios en `legacy/App` y `legacy/ApiBaguer`, que siguen vivas.
- Modificar los procedimientos (ADR-001).
- El SQL de alta del submódulo, que lo hace el arquitecto (D13).
- Mostrar en la tarjeta Código de OP, Proyecto, UndsCerradas o DiasAtraso (D9).
- Totales en el resumen (D15).
- Validar el permiso en el backend (D13).
- «En espera».

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | `feature/SR-002` nace de `feature/SR-001` en los dos repos | Worktrees desde `feature/SR-001` |
| D2 | Submódulo en Producto con el código `PCC_OPC` | Entrada en el mapa de rutas de submódulos de Producto; acción en `ProductoController` |
| D3 | REQ nuevo, arquitectónico | Spec completa, no hijo |
| D4 | Pantalla nativa con JSON, sin WebView | No se usa la vista Razor de legacy |
| D5 | Un solo GET que devuelve `{resumen[], items[]}` con los dos SP | Repositorio Dapper con dos llamadas `StoredProcedure` en la misma consulta |
| D6 | Rango por defecto de hoy − 1 año a hoy | Valores iniciales del estado |
| D7 | Filtros arriba y pestañas «OP» y «Resumen» debajo | Un estado con la pestaña activa y un solo resultado compartido por las dos pestañas |
| D8 | «Todas» por defecto; el cliente omite el parámetro y ConnectionAPI pone `**TODAS**` | Parámetros de marca, género y tipo de prenda opcionales en el contrato |
| D9 | La tarjeta muestra solo lo que pinta legacy; el JSON trae todos los campos | DTO completo; la tarjeta usa un subconjunto |
| D10 | Solo consulta al tocar «Consultar»; antes hay un estado inicial | Estado inicial sin llamada al entrar |
| D11 | Textos de validación literales de legacy | «La fecha inicial no debe ser menor.» |
| D12 | Opciones de filtros desde `api/producto/marcas`, `generos` y `tipos-prenda`, con «Todas» agregado en el cliente | Sin endpoint nuevo de filtros |
| D13 | Solo `[Authorize]`; sin SQL; alta manual de `PCC_OPC` | Prerrequisito operativo OPS-SR-002-1 |
| D14 | Fechas dd/MM/yyyy, selector hasta hoy; costos con `$`, miles y sin decimales | Selector con la fecha máxima por defecto |
| D15 | Resumen sin totales | Tabla directa del SP |
| D16 | Tras consultar, los filtros se pliegan en «N OP encontradas» con «Filtros» | El conteo es el número de ítems que devolvió la consulta |
| D17 | «Unid. prod.» como texto tal cual | Campo `string` en el resumen |
| D18 | El mockup `docs/mockups/SR-002-pcc-op-por-cerrar.html` es el contrato visual | Tarjeta, pestañas, filtros plegables y estados según el mockup |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET api/producto/pcc-op-por-cerrar?desde=yyyy-MM-dd&hasta=yyyy-MM-dd[&marca][&genero][&tipoPrenda]` | `flutter/ConnectionAPI` | Nuevo. Llama a `APP_SRCerrarOPResumen` y `APP_SRCerrarOP` con `fechaDesde`, `fechaHasta`, `marca`, `genero` y `tipoPrenda`. Si falta un filtro o viene vacío, pasa `**TODAS**`. El validador exige las dos fechas y que `desde ≤ hasta`; si no, responde 400 |
| `GET api/producto/marcas`, `generos`, `tipos-prenda` | `flutter/ConnectionAPI` | Existentes, sin cambio |
| Submódulo `PCC_OPC` bajo Producto | BD compartida | Alta manual del arquitecto (OPS-SR-002-1) |
| Pantalla «PCC Op por Cerrar» | `flutter/MobileBaguer` | Nueva. Consume los cuatro GET |

Forma de la respuesta, con el envoltorio que use `ProductoController`:

```json
{
  "resumen": [ { "marca": "Baguer", "tipoPrenda": "Jean", "undsProducir": "1250", "ref": "8" } ],
  "items": [
    { "codigo": "OP-24581", "nombreRef": "Jean slim tiro alto", "marca": "Baguer", "undsCerradas": 0,
      "foto": "https://…", "fechaCierre": "2026-10-15T00:00:00", "diasAtraso": 3, "programadas": 1250,
      "costoCierre": 18450000, "proyecto": 24581, "costoPresupuesto": 17900000, "prorroga": "Sin prórroga" }
  ],
  "mensaje": null
}
```

## 7. Despliegue

**Linaje:** `feature/SR-002` nace de `feature/SR-001` en ConnectionAPI y MobileBaguer (D1). En ConnectionAPI, los commits de SR-001 ya están en `origin/dev`. Tren SR-001 → SR-002: un solo PR por repo y un solo deploy cuando SR-002 pase `/qa`.

**SQL / DDL:** no hay. Los SP ya están publicados en la BD compartida.

**Pre-requisitos operativos:**
- OPS-SR-002-1: el arquitecto crea el submódulo `PCC_OPC` bajo Producto y lo asigna a los usuarios.
- OPS-SR-002-2: antes de cerrar la implementación, confirmar con `sp_helptext` que existen `APP_SRCerrarOPResumen` y `APP_SRCerrarOP` y revisar estos puntos (el agente no tiene acceso a datos):
  - Los nombres exactos de los parámetros, porque Dapper los enlaza por nombre.
  - Las columnas y sus tipos.
  - Qué fecha filtra el rango.
  - Si `Foto` es una URL completa.

**Orden de deploy entre repos:** primero ConnectionAPI, luego MobileBaguer.

## 8. Dependencias y deuda

- **Depende de:** SR-001, que está sin desplegar y con verificaciones pendientes. SR-002 va encima de su rama.
- **Toca lo mismo que:** SR-001 (`ProductoController`, registro de submódulos, rutas, inyección de dependencias y las vistas de PCC Corte que se vuelven compartidas).
- **Incógnitas que se verifican al implementar:**
  - El cuerpo de los SP (OPS-SR-002-2).
  - Si legacy colapsa filas con el mismo `Codigo` (NHibernate lo toma como Id) mientras ConnectionAPI devuelve todas. Se verifica comparando conteos contra legacy.
- **Deuda documentada:**
  - Los textos de validación legacy son imprecisos (D11).
  - «Unid. prod.» y «Ref.» llegan como texto (D17).
  - El backend no valida el permiso (D13).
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
