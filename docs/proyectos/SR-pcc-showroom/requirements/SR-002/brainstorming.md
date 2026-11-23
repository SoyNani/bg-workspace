# SR-002 · Brainstorming — Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter

> **Fecha:** 2026-11-09 · **Tamaño:** arquitectónico (submódulo nuevo con endpoints en dos repos; el informe legacy es una vista Razor, no JSON) · **Nace de:** `feature/SR-001` (ConnectionAPI y MobileBaguer)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «Necesito que analices como esta construido el modulo de PCC Corte en la app de legacy de xamarin con su implementacion en front App y backend ApiBaguer, y que esa misma logica te la lleves a mi app de flutter mobileBaguer y mi backend de connectionAPI [...]» — Laura Lopez, `/roadmap SR-01`, 2026-11-09. En la entrevista del roadmap el alcance se amplió a «PCC Op por Cerrar». Bloque SR-002 de `../../roadmap.md`.

## 2. Terreno verificado

Mapa completo en `docs/contexto/PCCO.md` (subagente, lectura de código, 2026-11-09).

- **App legacy:** filtros Marca, Género y Prenda (por defecto `**TODAS**`) y fechas desde y hasta (por defecto hoy − 1 año y hoy). Hay un botón Consultar. Las opciones salen de `POST ShowRoom/FiltrosPccOp` (SP `APP_Marcas`, `APP_Genero`, `APP_TipoPrenda`). El informe se abre en un WebView embebido con la URL `ShowRoom/InformePCC?Token&FechaDesde=yyyy-MM-dd&FechaHasta&Marca&Genero&TipoPrenda`.
- **Validaciones de la App:** desde > hasta y selectores vacíos, con dos textos erróneos («La fecha inicial no debe ser menor.» y, en Prenda, «Debe seleccionar la marca»).
- **API legacy, `InformePCC`:** GET que no valida el token (la validación está comentada). Llama a `APP_SRCerrarOPResumen` y a `APP_SRCerrarOP` con `fechaDesde, fechaHasta, marca, genero, tipoPrenda`, todo como texto.
- **Vista Razor:**
  - RESUMEN, una tabla con Marca, Tipo Prenda, Unid. Prod. y Ref., sin totales.
  - DETALLE, una tarjeta por OP con la foto, Costo OP y Presu OP (`#,###`), Programadas, Fecha Cierre `dd/MM/yyyy`, Prórroga, Marca y NombreRef.
  - No pinta Codigo, Proyecto, UndsCerradas ni DiasAtraso.
- **Entidades:** el detalle trae Codigo, NombreRef, Marca, UndsCerradas int, Foto, FechaCierre DateTime, DiasAtraso int, Programadas int, CostoCierre double, Proyecto int, CostoPressupuesto double y Prorroga. El resumen trae todo como string.
- **Precedente en Flutter:** Cierres OP (también Razor en legacy) se dibujó nativo, sin WebView. Reusa `FiltrosBloc` de Más vendido, que pide `GET api/producto/marcas|generos|tipos-prenda` (esos endpoints ya existen en ConnectionAPI con los mismos SP). Usa fechas por defecto hoy − 30 → hoy y `'TODAS'` sin asteriscos.
- **No existe en ConnectionAPI:** nada de `APP_SRCerrarOP*`.
- **SR-001 que se da por hecho:**
  - ConnectionAPI: `715ad78` y `bf5c25c` ya están en `origin/dev`.
  - MobileBaguer `feature/SR-001`: submódulo `pcc_corte`, `PCC_COR`, rutas, DI, `FechaSelector.lastDate` y las vistas vacío, error y shimmer.
  - Riesgo: el rango cambia `auth.dart` a `biometry: true` fijo, que parece de depuración.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | El informe legacy es una vista Razor (`ShowRoom/InformePCC`): ¿en Flutter se dibuja nativo con JSON? | resuelta en D4 y D5 |
| 2 | Código del submódulo (patrón `PCC_XXX`) y su alta en la BD | resuelta en D2 y D13 |
| 3 | Endpoint de filtros (`ShowRoom/FiltrosPccOp`) y su SP | resuelta en D12 |
| 4 | Semántica de los SP, qué fecha filtra el rango, tipos reales y si `Foto` es URL completa | abierta: `sp_helptext` al implementar (sin acceso a datos) |
| 5 | Con NHibernate, si filas con `Codigo` repetido se colapsan en legacy y con Dapper salen todas | abierta: comparar conteos legacy vs ConnectionAPI al verificar |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | `feature/SR-002` nace de `feature/SR-001` en ConnectionAPI y MobileBaguer (tren SR-001 → SR-002) | Toca lo mismo que SR-001 (`ProductoController`, submódulos, rutas, DI); roadmap | 2026-11-09 |
| D2 | El submódulo vive en Producto con el código `PCC_OPC` | ADR-002 (patrón `PCC_XXX`); no se confunde con `OP_CRR` | 2026-11-09 |
| D3 | REQ nuevo, no hijo de SR-001; tamaño arquitectónico | El informe legacy es vista Razor: hay que definir endpoints y dibujo | 2026-11-09 |
| D4 | La pantalla se dibuja nativa en Flutter con JSON de ConnectionAPI, sin WebView | Precedente de Cierres OP; la vista legacy es pública sin token y depende de ApiBaguer | 2026-11-09 |
| D5 | Un solo GET en `ProductoController` con `desde`, `hasta`, `marca`, `genero` y `tipoPrenda` que devuelve `{resumen[], items[]}` llamando a `APP_SRCerrarOPResumen` y `APP_SRCerrarOP` sin modificarlos | Legacy llama a los dos SP en la misma petición; ADR-001 | 2026-11-09 |
| D6 | El rango por defecto es de hoy − 1 año a hoy | Paridad con legacy | 2026-11-09 |
| D7 | Filtros arriba y debajo dos pestañas: «OP», con una tarjeta por OP, y «Resumen», con la tabla | Las 120 tarjetas con foto no tapan el resumen; mismo patrón de pestañas que PCC Corte | 2026-11-09 |
| D8 | Marca, Género y Tipo de prenda arrancan en «Todas». Cuando está elegido, el cliente no manda el parámetro y ConnectionAPI lo convierte en `**TODAS**` antes de llamar al SP | Paridad con legacy (`_todo`) sin exponer el literal del SP en el contrato | 2026-11-09 |
| D9 | La tarjeta muestra solo lo que pinta legacy: Foto, Costo OP, Presu OP, Programadas, Fecha Cierre, Prórroga, Marca y NombreRef. El JSON trae todos los campos del SP | Decisión del arquitecto: «lo que sea que se hacía en la legacy» | 2026-11-09 |
| D10 | El informe se consulta solo al tocar «Consultar»; antes se ve un estado inicial | Paridad con legacy; evita una consulta de un año con fotos en cada entrada | 2026-11-09 |
| D11 | Los textos de validación se copian literales de legacy: «La fecha inicial no debe ser menor.» (desde > hasta). Los de selectores vacíos («Debe seleccionar la marca», etc.) se conservan, aunque con «Todas» por defecto no se disparan | Decisión del arquitecto | 2026-11-09 |
| D12 | Las opciones de los filtros salen de los GET existentes `api/producto/marcas`, `generos` y `tipos-prenda` (mismos SP que `FiltrosPccOp`), con «Todas» agregado en el cliente | Reuso; no hace falta un endpoint nuevo de filtros | 2026-11-09 |
| D13 | El endpoint solo valida el token (`[Authorize]`); no hay SQL en el REQ y el arquitecto da de alta y asigna `PCC_OPC` a mano | Igual que SR-001 D7 y D8 y que el resto de `ProductoController` | 2026-11-09 |
| D14 | Las fechas se muestran en dd/MM/yyyy y el selector no deja pasar de hoy. Los costos van con `$` y separador de miles, sin decimales | Producto en Flutter y Cierres OP; equivale a `#,###` de legacy | 2026-11-09 |
| D15 | El Resumen no tiene totales: es la tabla tal cual sale del SP (Marca, Tipo Prenda, Unid. Prod., Ref.) | Paridad; legacy no los calcula | 2026-11-09 |
| D16 | Tras consultar, los filtros se pliegan en una barra «N OP encontradas» con el botón «Filtros», como Cierres OP (variante B del mockup) | Decisión del arquitecto: más espacio para las tarjetas; el conteo lo calcula el cliente | 2026-11-09 |
| D17 | «Unid. prod.» del Resumen se muestra como texto tal cual llega del SP | Como SR-001 D10; paridad | 2026-11-09 |
| D18 | El mockup `docs/mockups/SR-002-pcc-op-por-cerrar.html` es el contrato visual, aprobado con D16 y D17 | Aprobado por el arquitecto | 2026-11-09 |
