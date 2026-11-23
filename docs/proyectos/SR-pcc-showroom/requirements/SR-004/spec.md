# SR-004: Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter

> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-10 · **Estado:** aprobada
> **Nace de:** `feature/SR-002` (tren) · **Rama:** `feature/SR-004` · **Roadmap:** `docs/proyectos/SR-pcc-showroom/roadmap.md`
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite. Mapa del módulo legacy: `docs/contexto/ENES.md`.

## 1. Resumen

«En espera» es la consulta del menú ShowRoom de la app legacy que lista las referencias detenidas, congeladas o en Zona Franca, con su stock y los días de traslado a tienda. Solo existe en legacy (código `ENES`), que pinta el resultado como una página web dentro de un WebView. En MobileBaguer y en ConnectionAPI no hay nada de esta consulta: cero pantallas y cero endpoints. Quien la usa tiene que seguir abriendo la app legacy.

La consulta pasa al módulo Producto de MobileBaguer con el código `PCC_ESP`, al lado de PCC Corte y PCC Op por Cerrar. La pantalla es nativa, con el lenguaje de PCC Op por Cerrar (filtros que se pliegan tras consultar). ConnectionAPI expone un endpoint JSON que llama los mismos SP de legacy sin modificarlos (ADR-001) y replica el cruce con Congelados, para que el resultado coincida con el de legacy. Es solo lectura.

## 2. Resultado esperado

- [ ] En Producto aparece «En espera» para quien tiene el submódulo `PCC_ESP`.
- [ ] La pantalla se titula «En espera» y, antes de consultar, muestra los filtros abiertos y un texto de ayuda, sin hacer ninguna consulta.
- [ ] Los filtros son «Marca» (hoja con buscador, arranca en «Todas»), «Género» (hoja con buscador, con «Todas», arranca vacío) y «Tipo de espera» (selector desplegable con «Congelado» y «Zona Franca», arranca vacío), con el botón «Consultar».
- [ ] Si falta Género o Tipo de espera, al tocar «Consultar» aparece «Debe seleccionar el género» o «Debe seleccionar el tipo de espera» y el campo se marca en rojo.
- [ ] Al consultar, los filtros se pliegan. En la barra superior aparece un icono de filtros que los abre y los cierra, y debajo una línea pequeña con «N referencias encontradas».
- [ ] Cada referencia se ve en una tarjeta con la foto vertical completa a la izquierda y, a la derecha, Referencia, Marca, Nombre, Stock y, solo si la referencia tiene stock en tienda, «Stock tienda» con los días de traslado. Al tocar la foto se ve en grande.
- [ ] Con «Congelado», la lista solo trae las referencias que están en la lista de congelados del WMS, como en legacy.
- [ ] Se ven los estados de carga, vacío («No hay referencias en espera») y error («Error al cargar las referencias», con «Reintentar»).

## 3. Criterios de aceptación

1. Dado un usuario con `PCC_ESP`, cuando abre Producto, entonces ve «En espera». Sin el submódulo, no lo ve.
2. Dado que abre «En espera», entonces ve Marca en «Todas», Género y Tipo de espera sin escoger, el texto de ayuda, y no se hace ninguna llamada a `api/producto/en-espera`.
3. Dado Género vacío, cuando toca «Consultar», entonces ve «Debe seleccionar el género», Género queda en rojo y no se hace la llamada. Igual con Tipo de espera y «Debe seleccionar el tipo de espera».
4. Dado Marca en «Todas», Género «Mujer» y Tipo de espera «Zona Franca», cuando consulta, entonces la llamada va sin `marca`, ConnectionAPI ejecuta `APP_SREnEspera` con `**TODAS**`, `Mujer`, `Zona Franca`, y la cantidad de referencias coincide con legacy para los mismos filtros.
5. Dado Tipo de espera «Congelado», cuando consulta, entonces ConnectionAPI también ejecuta `SBERP_WMSCongelados` y solo devuelve las referencias de `APP_SREnEspera` que aparecen en esa lista. El conteo coincide con legacy para los mismos filtros.
6. Dada una llamada sin `tipoEspera`, o con `tipoEspera=Otro`, entonces ConnectionAPI responde 400 y no ejecuta ningún SP. Una llamada sin `genero` es válida y ejecuta `APP_SREnEspera` con `**TODAS**` en género (D14).
7. Dada una consulta que trae 6 referencias, entonces los filtros quedan plegados, se lee «6 referencias encontradas» (y «1 referencia encontrada» con una sola), y el icono de filtros los vuelve a abrir con los valores usados.
8. Dada una referencia con `stockTienda` = «Si» y `diasTraslado` 3, entonces la tarjeta muestra «Stock tienda» con «3 días» (con 1, «1 día»). Con `stockTienda` = «No», no muestra «Stock tienda».
9. Dada una referencia con `stock` «15840», entonces la tarjeta muestra «15840» tal como llega. Una referencia sin foto muestra un marcador. Una foto vertical se ve completa, sin recorte.
10. Dado que `api/producto/generos` trae `TODAS` o `**TODAS**` en la lista, entonces la hoja de Género ofrece una sola «Todas», fija arriba. Con Género en «Todas», la llamada va sin `genero` (D14).
11. Dado que el servidor devuelve una lista vacía, entonces se ve «No hay referencias en espera». Dado un error, entonces se ve «Error al cargar las referencias», y «Reintentar» repite la misma consulta.

## 4. Alcance

**Incluido:**
- Endpoint `GET api/producto/en-espera` en ConnectionAPI con Clean Architecture + CQRS + MediatR + Dapper (Query, Handler y Validator).
- El cruce con `SBERP_WMSCongelados` para «Congelado».
- La pantalla «En espera» en MobileBaguer, con capas domain, data y presentation, y su registro como submódulo `PCC_ESP` de Producto.

**Excluido:**
- Modificar `APP_SREnEspera`, `SBERP_WMSCongelados`, `APP_Marcas` o `APP_Genero` (ADR-001).
- Tocar la app legacy.
- Convertir Stock a número o recalcular los días de traslado: se muestran como llegan (D11).
- Permisos por botón: la pantalla no tiene acciones.
- Validar el submódulo en el servidor: el endpoint valida el token, como el resto de Producto.
- El alta de `PCC_ESP` en la BD: la hace la arquitecta (OPS-SR-004-1).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | `feature/SR-004` nace de SR-002, en el tren | MobileBaguer desde `feature/SR-002`; ConnectionAPI desde `dev`, que ya contiene SR-002 |
| D2 | Submódulo de Producto con el código `PCC_ESP` | Registro en el mapa de submódulos de Producto |
| D3 | REQ nuevo, no hijo | Spec completa |
| D4 | ConnectionAPI con Clean Architecture + CQRS + MediatR + Dapper; Flutter con domain, data y presentation; sin modificar los SP | Skill `dotnet-sp-endpoint`; ADR-001 |
| D5 | Tamaño arquitectónico | Mockup y spec completa |
| D6 | Pantalla nativa con JSON, sin WebView | Endpoint JSON nuevo; la vista Razor de legacy no se usa |
| D7 | Filtros como legacy: Marca en «Todas»; Género y Tipo de espera obligatorios; consulta solo con «Consultar» | Validación en la pantalla y en el Validator |
| D8 | Tarjeta con los campos de legacy y foto vertical completa | Widget de la tarjeta |
| D9 | ConnectionAPI replica el cruce con `SBERP_WMSCongelados` solo con «Congelado» | El repositorio llama los dos SP; el filtro se hace en el Handler o el repositorio |
| D10 | Contrato `GET api/producto/en-espera?marca&genero&tipoEspera`: marca opcional (`**TODAS**` en el repositorio), genero y tipoEspera obligatorios (genero pasa a opcional en D14), tipoEspera solo «Congelado» o «Zona Franca»; marcas y géneros reusan los endpoints existentes | Query, Handler, Validator; Tipo de espera es una lista fija en la app |
| D11 | Tipos como en legacy: `stock` y `stockTienda` texto, `diasTraslado` entero | La app compara `stockTienda` con «Si» |
| D12 | «Tipo de espera» es un selector desplegable en línea | Sin hoja ni buscador para ese filtro |
| D13 | El mockup `docs/mockups/SR-004-en-espera.html` es el contrato visual, con sus textos | Página, tarjeta, filtros y estados según el mockup |
| D14 | 2026-11-11, pedido de la arquitecta: Género ofrece «Todas». Revisa D7, D10 y D13 en lo que toca a Género. Género sigue arrancando vacío y obligatorio de escoger; «Todas» es una opción más | La app manda la llamada sin `genero`; ConnectionAPI acepta `genero` opcional y envía `**TODAS**` al SP. Por verificar que `APP_SREnEspera` acepte `**TODAS**` en género |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET api/producto/en-espera?marca&genero&tipoEspera` (`[Authorize]`) | `flutter/ConnectionAPI` | Nuevo. 200 con la lista; 400 si falta `tipoEspera`, o si `tipoEspera` no es «Congelado» o «Zona Franca» |
| `EXEC APP_SREnEspera @Marca, @Genero, @TipoEspera` (posicional, los tres texto) | BD (lectura) | Sin cambio en el SP. Sin `marca` o sin `genero`, se envía `**TODAS**` |
| `EXEC SBERP_WMSCongelados` (sin parámetros) | BD (lectura) | Sin cambio. Solo con «Congelado»; conexión por defecto |
| `GET api/producto/marcas` y `GET api/producto/generos` | `flutter/ConnectionAPI` | Sin cambio; la app los reusa |
| Submódulo `PCC_ESP` en Producto | `flutter/MobileBaguer` | Nuevo; ruta a la pantalla «En espera» |

Respuesta de `api/producto/en-espera`, un elemento por referencia:

```json
[{ "referencia": "2104587", "nombreRef": "JEAN SKINNY TIRO ALTO", "marca": "Baguer",
   "foto": "https://…/2104587.jpg", "stock": "15840", "stockTienda": "Si", "diasTraslado": 3 }]
```

## 7. Despliegue

**Linaje:** `feature/SR-004` nace de `feature/SR-002` en MobileBaguer y de `dev` en ConnectionAPI (D1). Va en el tren SR-001 → SR-002 → SR-004 y es su punta.
**SQL / DDL:** sin SQL. Los SP ya están publicados en la BD compartida.
**Pre-requisitos operativos:** OPS-SR-004-1. Antes del deploy, la arquitecta da de alta el submódulo `PCC_ESP` en Producto y lo asigna a quienes hoy usan «En espera» en legacy.
**Orden de deploy entre repos:** primero ConnectionAPI, después MobileBaguer.

## 8. Dependencias y deuda

- **Depende de:** SR-002, por el linaje y por el selector con buscador compartido de Producto, que solo existe en `feature/SR-002`. Sale después de SR-002.
- **Toca lo mismo que:** SR-002 (registro de submódulos de Producto, rutas, inyección de dependencias, `ProductoController`). Como nace de su rama, no hay conflicto mientras SR-002 no cambie.
- **Incógnitas que se cierran en `/planear`:**
  - La columna por la que se cruza con `SBERP_WMSCongelados` (`generico` contra la referencia): se confirma con el código legacy y con `sp_helptext`.
  - Si `APP_SREnEspera` ya filtra los congelados. Si lo hace, el cruce no cambia el resultado y se deja igual, por paridad (D9).
- **Deuda documentada:**
  - `stock` llega como texto y se muestra así (D11, ADR-001).

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-10 |
| Plan | aprobado, 2026-11-10 (T1–T4) |
| Implementación | T1–T4 con código, verificaciones pendientes |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
