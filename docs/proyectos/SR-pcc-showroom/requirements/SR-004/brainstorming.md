# SR-004 · Brainstorming — Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter

> **Fecha:** 2026-11-10 · **Tamaño:** arquitectónico · **Nace de:** `feature/SR-002` (tren, roadmap)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «necesito que migremos el modulo de En espera, que esta dentro de showroom en la app legacy, y lo lleves al modulo de flutter en producto con su backend en connection, recuerda que el backend debe quedar con la arquitectura de Clean Architecture + CQRS + MediatR + Dapper y la app de flutter debe quedar en clean arquitecture en domain, data y presentation.» — Laura Lopez, `/roadmap SR-004`, 2026-11-10. Bloque SR-004 de `../../roadmap.md`.

## 2. Terreno verificado

Mapa legacy: `docs/contexto/ENES.md`. Reconocimiento de código con `git fetch`, 2026-11-10.

- **Linaje:**
  - MobileBaguer: `origin/dev` es `f6cfa120` y no contiene SR-002. `origin/feature/SR-002` es `c8b8d64d` y agrega `PCC_OPC` y el `SearchableBottomSheet` compartido, que solo existen en esa rama.
  - ConnectionAPI: `origin/dev` es `d677c2ca` y ya contiene SR-002 (`b3c71f40`).
- **Legacy:** una pantalla de solo lectura, con los filtros nativos y el informe en un WebView Razor.
  - SP: `EXEC APP_SREnEspera :Marca, :Genero, :TipoEspera`.
  - Con «Congelado», el controller llama además a `SBERP_WMSCongelados` y deja en memoria solo las referencias que salen en esa lista.
  - Tipo de espera es una lista fija en código: Congelado y Zona Franca.
  - Entidad `ProductoEnEspera`: `Stock` y `StockTienda` vienen como texto, y `DiasTraslado` como int.
- **Plantilla Menos Vendido** (`GET api/producto/menos-vendidos`):
  - Tiene Query y Handler, pero no Validator. Valida dentro del Handler con `ArgumentException`.
  - No traduce a `**TODAS**`.
  - En Flutter tiene su propio bloc de filtros.
- **Patrón PCC Op por Cerrar (SR-002):**
  - En ConnectionAPI, Query, Handler y Validator. El repositorio traduce un filtro nulo a `**TODAS**` con `FiltroOTodas` y llama los SP con `EXEC` por posición.
  - En Flutter, el filtro nulo es «Todas». `SearchableBottomSheet` lleva «Todas» fija arriba.
- **`SBERP_*` en ConnectionAPI:** cuatro repositorios los llaman con `CreateConnection()`, la conexión por defecto. No hay ningún `SBERP_WMS*`.
- **`api/producto/marcas` y `generos`:** usan `APP_Marcas` y `APP_Genero` y no agregan «Todas» en código.
- **Nada de En espera existe** en Flutter ni en ConnectionAPI.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | Si `APP_SREnEspera` ya filtra los congelados | cubierta por D9 (el cruce se hace igual; sp_helptext lo confirma) |
| 2 | Si `APP_Genero` trae `**TODAS**` | cerrada por D13: Género no ofrece «Todas» y la app descarta `TODAS` si llega |
| 3 | Columna por la que se cruza con `SBERP_WMSCongelados` (`generico` vs Referencia) | abierta: confirmar con el código legacy al planear y con sp_helptext |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | `feature/SR-004` nace de SR-002, en el tren. MobileBaguer arranca desde `feature/SR-002` y ConnectionAPI desde `dev`, que ya contiene SR-002 | Roadmap: toca lo mismo que SR-002 | 2026-11-10 |
| D2 | Submódulo en Producto con el código `PCC_ESP` | Roadmap; patrón de ADR-002 | 2026-11-10 |
| D3 | REQ nuevo, no hijo | Capacidad nueva; no modifica un resultado entregado | 2026-11-10 |
| D4 | ConnectionAPI con Clean Architecture + CQRS + MediatR + Dapper (skill `dotnet-sp-endpoint`); Flutter con domain, data y presentation; sin modificar los SP (ADR-001) | Idea verbatim; ADR-001 | 2026-11-10 |
| D5 | Tamaño arquitectónico: mockup y spec completa | Submódulo nuevo en dos repos, informe Razor en legacy y cruce con Congelados | 2026-11-10 |
| D6 | La pantalla se dibuja nativa con JSON de ConnectionAPI, sin WebView | Precedente de SR-002 y Cierres OP | 2026-11-10 |
| D7 | Filtros como legacy: Marca arranca en «Todas», Género y Tipo de espera arrancan vacíos y son obligatorios. Solo se consulta al tocar «Consultar» | Paridad con legacy | 2026-11-10 |
| D8 | La tarjeta lleva los campos de legacy: foto, Stock, «Stock tienda» con los días de traslado (solo si StockTienda = «Si»), Referencia, Marca y Nombre. La foto va vertical y completa, como en Cierres OP (SR-003 D16) | Paridad con legacy | 2026-11-10 |
| D9 | ConnectionAPI replica el cruce de legacy. Con «Congelado», llama `APP_SREnEspera` y `SBERP_WMSCongelados` y deja solo las referencias que están en la segunda lista. Con «Zona Franca», solo el primero. Los SP no se tocan | Paridad del conteo con legacy; ADR-001 | 2026-11-10 |
| D10 | Contrato `GET api/producto/en-espera?marca&genero&tipoEspera`. Marca es opcional: sin ella, el repositorio manda `**TODAS**`, como en SR-002. Género y tipoEspera son obligatorios: si faltan, o si tipoEspera no es «Congelado» o «Zona Franca», responde 400. Va con Query, Handler y Validator. Tipo de espera es una lista fija en la app. Marcas y géneros reusan `api/producto/marcas` y `generos` | Patrón de PCC Op por Cerrar; aprobado | 2026-11-10 |
| D11 | Los tipos quedan como en legacy: `stock` y `stockTienda` son texto («Si»/«No») y `diasTraslado` es entero. La app muestra «Stock tienda» cuando `stockTienda` es «Si» | «como esté en la legacy» | 2026-11-10 |
| D12 | «Tipo de espera» es un selector desplegable en línea, con «Congelado» y «Zona Franca», sin hoja inferior ni buscador. Marca y Género usan la hoja con buscador de SR-002 | Elección de la arquitecta ante las variantes A/B del mockup | 2026-11-10 |
| D13 | Mockup aprobado: `docs/mockups/SR-004-en-espera.html` es el contrato visual. Lleva filtros plegables con un icono en el AppBar, «N referencias encontradas» en línea pequeña, tarjeta con foto vertical completa, Stock y «Stock tienda» con «N días». Los textos de vacío («No hay referencias en espera») y de error («Error al cargar las referencias», con «Reintentar») son nuevos, porque legacy no los tiene. La validación usa los textos de legacy con tilde: «Debe seleccionar el género» y «Debe seleccionar el tipo de espera». Género no ofrece «Todas» y se descarta `TODAS` si el servidor lo trae | Aprobación del mockup | 2026-11-10 |
