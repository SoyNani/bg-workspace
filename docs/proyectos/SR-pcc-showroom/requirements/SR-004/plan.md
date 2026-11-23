# Plan · SR-004 · Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/SR-004-en-espera.html` · **Aprobado:** 2026-11-10
> **Linaje:** `feature/SR-004` nace, por repo, de:
> - `flutter/MobileBaguer` → `feature/SR-002` (`c8b8d64d`).
> - `flutter/ConnectionAPI` → `dev` (`d677c2ca`, ya contiene SR-002).
>
> Tren: SR-001 → SR-002 → SR-004 (punta).
> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Depende de:** SR-002
> **Reparto:** una persona

## Restricciones

- No se modifica ningún SP: `APP_SREnEspera`, `SBERP_WMSCongelados`, `APP_Marcas` ni `APP_Genero` (ADR-001). Los SP se llaman con `EXEC` y parámetros por posición, como hace PCC Op por Cerrar (`ProductoRepository`).
- No se tocan PCC Corte ni PCC Op por Cerrar, ni sus endpoints, salvo para reusar `SearchableBottomSheet` y la conexión por defecto.
- ConnectionAPI sigue Clean Architecture + CQRS + MediatR + Dapper (skill `dotnet-sp-endpoint`). MobileBaguer va en domain, data y presentation, con `AppColors` y Poppins.
- `stock` y `stockTienda` pasan como texto y `diasTraslado` como entero (D11). No hay conversión ni recálculo.
- Sin permisos por botón ni validación del submódulo en el servidor (spec §4).
- En MobileBaguer, `test/` está en `.gitignore`: los tests nuevos se agregan con `git add -f`. `pubspec.lock` no se commitea.
- ConnectionAPI no tiene proyecto de pruebas, y este plan no lo crea. Su verificación es `dotnet build` más requests contra local o dev, nunca contra PROD.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «En Producto aparece «En espera» para quien tiene el submódulo `PCC_ESP`.» | T1 |
| «La pantalla se titula «En espera» y, antes de consultar, muestra los filtros abiertos y un texto de ayuda, sin hacer ninguna consulta.» | T1, T3 |
| «Los filtros son «Marca» (hoja con buscador, arranca en «Todas»), «Género» (hoja con buscador, arranca vacío, sin «Todas») y «Tipo de espera» (selector desplegable con «Congelado» y «Zona Franca», arranca vacío), con el botón «Consultar».» | T3 |
| «Si falta Género o Tipo de espera, al tocar «Consultar» aparece «Debe seleccionar el género» o «Debe seleccionar el tipo de espera» y el campo se marca en rojo.» | T3 |
| «Al consultar, los filtros se pliegan. En la barra superior aparece un icono de filtros que los abre y los cierra, y debajo una línea pequeña con «N referencias encontradas».» | T3 |
| «Cada referencia se ve en una tarjeta con la foto vertical completa a la izquierda y, a la derecha, Referencia, Marca, Nombre, Stock y, solo si la referencia tiene stock en tienda, «Stock tienda» con los días de traslado. Al tocar la foto se ve en grande.» | T4 |
| «Con «Congelado», la lista solo trae las referencias que están en la lista de congelados del WMS, como en legacy.» | T2 |
| «Se ven los estados de carga, vacío («No hay referencias en espera») y error («Error al cargar las referencias», con «Reintentar»).» | T3 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | Request con Zona Franca contra local o dev; la pantalla mínima lista el resultado |
| 2 | T2, T3 | T2 ∥ T3 (repos distintos) | Conteo con Congelado igual a legacy; pantalla según el mockup |
| 3 | T4 | — | Tarjeta según el mockup con fotos reales |

---

### Task 1: Bala trazadora: endpoint En espera y submódulo `PCC_ESP` con lista mínima
**Repo:** `flutter/ConnectionAPI` y `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · mecánico, calca PCC Op por Cerrar
**Qué entrega:** Quien tiene `PCC_ESP` ve «En espera» en Producto. Al entrar, la pantalla no consulta. Con Género y Tipo de espera escogidos en filtros básicos, «Consultar» trae del API las referencias en espera y las lista con Referencia y Nombre. El API responde 400 si falta género o tipo, o si el tipo no es válido.
**Files:**
- ConnectionAPI (Create):
  - `Application/Features/Producto/EnEspera/{GetEnEsperaQuery, GetEnEsperaHandler, GetEnEsperaValidator}.cs` — consulta, orquestación y validación.
  - `Application/DTOs/Producto/EnEsperaDTO.cs` — la respuesta de spec §6.
  - `Domain/Entities/Producto/EnEsperaEntity.cs` — la fila del SP.
- ConnectionAPI (Modify):
  - `API/Controllers/ProductoController.cs` — `[HttpGet("en-espera")]`, `[Authorize]`, marca, genero y tipoEspera `[FromQuery]`.
  - `Domain/Interfaces/Producto/IProductoRepository.cs` y `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs` — `EXEC APP_SREnEspera` con los parámetros por posición; marca nula o vacía pasa a `**TODAS**` con `FiltroOTodas`.
- MobileBaguer (Create, bajo `lib/`):
  - `domain/producto/entities/en_espera_entity.dart`, `domain/producto/interfaces/en_espera_repository_interface.dart`, `domain/producto/usecases/consultar_en_espera_usecase.dart`.
  - `data/producto/models/en_espera_model.dart`, `data/producto/repositories/en_espera_repository_impl.dart`, `data/producto/source/en_espera_api_service.dart`.
  - `presentation/modules/producto/en_espera/{bloc,pages,widgets}/` — bloc con eventos y estados, y la página mínima.
- MobileBaguer (Modify, bajo `lib/`):
  - `core/services/modules_service.dart` — `'PCC_ESP': '/en-espera'`.
  - `presentation/core/router/app_router.dart` — la ruta `/en-espera`.
  - `core/di/service_locator.dart` — ApiService, Repository y Usecase como lazySingleton, y Bloc como factory.
  - `core/constants/api_urls.dart` — `enEspera = 'producto/en-espera'`.
  - `core/config/images/module_images.dart` — la imagen del submódulo.
**Contrato:** `GET api/producto/en-espera?marca&genero&tipoEspera` (spec §6).
- 200: `[{referencia, nombreRef, marca, foto, stock, stockTienda, diasTraslado}]`, con `stock` y `stockTienda` como texto y `diasTraslado` como int.
- 400 si falta `genero`, si falta `tipoEspera`, o si `tipoEspera` no es «Congelado» ni «Zona Franca». El Validator compara sin distinguir mayúsculas, como legacy (`ToLower`).
- `marca` es opcional. La app no la envía cuando está en «Todas».
**Costura de prueba:** en MobileBaguer:
- `test/data/producto/en_espera_api_service_test.dart`: con marca nula no se envía `marca`; se envían `genero` y `tipoEspera`; el JSON se mapea con los tipos de D11.
- `test/presentation/producto/en_espera/en_espera_bloc_test.dart`, con `bloc_test` y `mocktail`: carga → éxito con la lista, y carga → error.

En ConnectionAPI no hay harness: la verificación es manual.
**Verificación:**
- `dotnet build MobileBaguerAPI.sln` sin errores.
- Contra local o dev, `GET api/producto/en-espera?genero=Mujer&tipoEspera=Zona Franca` responde 200 con la lista, y su conteo coincide con legacy para los mismos filtros.
- `?tipoEspera=Otro` y `?genero=Mujer` sin tipo responden 400.
- `flutter test` en verde y `flutter analyze` sin warnings.
- [ ] Hecha · evidencia: código en ConnectionAPI `9a83a3c` y MobileBaguer `b89bae3d`. El endpoint usa `EXEC APP_SREnEspera @marca, @genero, @tipoEspera` en orden posicional, y `FiltroOTodas` solo para la marca. La revisión encontró un P0: el `.When` del Validator anulaba el `NotEmpty` de tipoEspera, y se corrigió separándolo en dos reglas. `dotnet build` sin errores; tests del servicio y del bloc en verde. P2 anotados: la imagen del submódulo reusa la de `PCC_OPC` como marcador, y el nombre de las columnas del SP está sin confirmar. **Falta: requests contra local o dev (200, los 400 y el conteo frente a legacy con Zona Franca).**

### Task 2: Cruce con Congelados en ConnectionAPI
**Repo:** `flutter/ConnectionAPI`
**Bloqueada por:** T1
**Ejecutor:** opus · regla de dominio con casos borde y paridad con legacy
**Qué entrega:** Con «Congelado», el endpoint deja solo las referencias de `APP_SREnEspera` que también trae `SBERP_WMSCongelados`, como en legacy. El conteo de la app coincide con el de legacy. Con «Zona Franca», el resultado no cambia.
**Files:**
- Create: `Domain/Entities/Producto/WmsReferenciaCongeladaEntity.cs` — la columna `generico`.
- Modify: `Domain/Interfaces/Producto/IProductoRepository.cs` y `Infrastructure/Persistence/Repositories/Producto/ProductoRepository.cs` — `EXEC SBERP_WMSCongelados` sin parámetros, con la conexión por defecto.
- Modify: `Application/Features/Producto/EnEspera/GetEnEsperaHandler.cs` — el cruce.
**Contrato:** es la regla de legacy (`ProductoEnEsperaController.cs:44-53`).
- Solo si `tipoEspera` es «congelado» sin distinguir mayúsculas, se llama además a `SBERP_WMSCongelados`.
- Se conserva cada fila de `APP_SREnEspera` cuyo `Referencia` sea igual, como string exacto (`==`, sin trim ni cambio de mayúsculas), a algún `generico` de esa lista.
- El orden de `APP_SREnEspera` se conserva.
- Con «Zona Franca» no se llama a `SBERP_WMSCongelados`.
- No se modifica ningún SP. Si `sp_helptext` muestra que `APP_SREnEspera` ya filtra los congelados, el cruce se deja igual, por paridad (D9).
**Costura de prueba:** verificación manual, porque ConnectionAPI no tiene proyecto de pruebas.
**Verificación:**
- `dotnet build` sin errores.
- Contra local o dev, `?genero=Mujer&tipoEspera=Congelado` devuelve el mismo conteo y las mismas referencias que legacy para los mismos filtros.
- El conteo con Zona Franca no cambia frente a T1.
- La evidencia anota los dos conteos.
- [ ] Hecha · evidencia: código en ConnectionAPI `14e406b`. El cruce está en `GetEnEsperaHandler`: si el tipo es «congelado» (con `ToLowerInvariant`), arma un `HashSet<string>` ordinal de `Generico` y filtra con `Where`, que conserva el orden. Con Zona Franca no llama al WMS. `dotnet build` sin errores. Revisores sin P0 ni P1. P2: con `Referencia` NULL y `generico` vacío, Dapper deja los dos como cadena vacía y cruzan, mientras que legacy no; es improbable. **Falta: conteo con Congelado frente a legacy, conteo con Zona Franca igual que en T1, y `sp_helptext` (D9).**

### Task 3: Pantalla completa según el mockup
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla
**Qué entrega:** La pantalla «En espera» queda como el mockup:
- Marca y Género se escogen en hojas con buscador; Marca arranca en «Todas» y Género no ofrece «Todas».
- Tipo de espera es un desplegable en línea.
- Si falta un filtro, aparecen los avisos de legacy y el campo se marca en rojo.
- Al consultar, los filtros se pliegan, el icono de filtros aparece en la barra superior y se lee «N referencias encontradas».
- Hay estados de carga, vacío y error con «Reintentar».
**Files:**
- Create, bajo `lib/presentation/modules/producto/en_espera/widgets/`: `en_espera_filtros.dart`, `en_espera_tipo_espera_dropdown.dart`, `en_espera_boton_filtros.dart`, `en_espera_conteo.dart`, `en_espera_loading_shimmer.dart`, `en_espera_empty_view.dart`, `en_espera_error_view.dart`.
- Modify: `pages/en_espera_page.dart` y el bloc, para guardar los filtros usados y que «Reintentar» repita la misma consulta.
- Reusa `presentation/modules/producto/shared/widgets/searchable_bottom_sheet.dart`.
**Contrato:** mockup `docs/mockups/SR-004-en-espera.html` (D13).
- Textos literales: «Debe seleccionar el género», «Debe seleccionar el tipo de espera», «N referencias encontradas» y su singular «1 referencia encontrada», «No hay referencias en espera», «Error al cargar las referencias» y «Reintentar».
- Género descarta `TODAS` y `**TODAS**` de la lista del servidor (criterio 10).
- Las opciones de Tipo de espera son una lista fija en la app.
**Costura de prueba:** `test/presentation/producto/en_espera/en_espera_page_test.dart`, con el bloc o el usecase simulados. Cubre:
- Al entrar no hay llamada.
- Sin género, ves el aviso y no hay llamada; lo mismo sin tipo.
- Tras el éxito, los filtros quedan plegados, el conteo está en plural y en singular, y el icono vuelve a abrirlos.
- La hoja de Género no ofrece «Todas».
- Los estados de vacío y error se ven, y «Reintentar» repite la consulta.
**Verificación:**
- `flutter test` en verde y `flutter analyze` sin warnings.
- Comparación visual a 390 px contra el mockup, que hace la arquitecta.
- [ ] Hecha · evidencia: código en MobileBaguer `5815fc65`. `opcionesSinTodas` y `opcionTodas` se movieron a `producto/shared/widgets/opciones_filtro.dart` sin cambiar comportamiento, para no importar desde PCC Op por Cerrar; PCC Op por Cerrar ahora los importa de ahí. Tipo de espera usa `MenuAnchor`. El botón «Actualizar» del AppBar está en el mockup. Tests: página 11 y bloc 12; antes la página estaba en 8 rojos. Suite 81/81. Revisores sin P0 ni P1 aceptados. P2: la vista de error muestra el mensaje del fallo bajo el título fijo, como PCC Op por Cerrar. Hay una fila de reintento si fallan las opciones de los filtros, también como PCC Op por Cerrar. Hay un `Color(0xFFFFE5E5)` suelto en el aviso. «Reintentar» repite la última consulta, no los filtros editados. **Falta: comparación visual a 390 px contra el mockup.** Ajuste D14 (2026-11-11): Género ofrece «Todas»; ConnectionAPI `39028c7` (genero opcional, `**TODAS**` al SP) y MobileBaguer `69632b8f` (opción en la hoja, la llamada va sin `genero`). Suite 94/94. **Falta: confirmar con `sp_helptext APP_SREnEspera` que acepte `**TODAS**` en género y comparar el conteo con legacy.**

### Task 4: Tarjeta de referencia en espera
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** T3
**Ejecutor:** sonnet · pantalla
**Qué entrega:** Cada referencia se ve en la tarjeta del mockup:
- Foto vertical completa a la izquierda, con un marcador si no hay foto, y en grande al tocarla.
- Referencia, Marca y Nombre.
- Stock tal como llega.
- «Stock tienda» con «N días» (o «1 día»), solo cuando `stockTienda` es «Si».
**Files:**
- Create: `lib/presentation/modules/producto/en_espera/widgets/en_espera_card.dart`.
- Modify: la página, para usar la tarjeta en la lista.
**Contrato:**
- Foto 3:4 con `BoxFit.contain`, como la tarjeta de Cierres OP (SR-003 D16).
- `stockTienda` se compara con «Si» (D11).
- `stock` se muestra sin formato.
**Costura de prueba:** `test/presentation/producto/en_espera/en_espera_card_test.dart`. Cubre:
- Con «Si» y 3 días, ves «Stock tienda» y «3 días»; con 1, «1 día»; con «No», no ves «Stock tienda».
- El stock «15840» se ve tal cual.
- Sin foto ves el marcador.
- Al tocar la foto se abre en grande.
**Verificación:**
- `flutter test` en verde.
- Contra dev, la arquitecta verifica a 390 px con una foto vertical real.
- [ ] Hecha · evidencia: código en MobileBaguer `2430bb54`. La foto es 120×160 con `BoxFit.contain`, con zoom propio calcado de Cierres OP. `stockTienda` se compara con «si» después de `trim` y `toLowerCase`. La etiqueta va en `FittedBox(scaleDown)`. 9 tests de la tarjeta; suite 91/91. Revisores sin P0 ni P1. P2: si la URL de la foto da 404, el marcador «Sin foto» igual abre el zoom; el zoom duplica el de otros módulos. **Falta: verificación a 390 px con una foto vertical real contra dev.**

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-SR-004-1 | Dar de alta el submódulo `PCC_ESP` en Producto y asignarlo a quienes usan «En espera» en legacy | arquitecta | antes |

## Riesgos residuales

- ConnectionAPI no tiene pruebas automáticas: la paridad del cruce depende de la comparación manual con legacy en T2.
- No se ve el cuerpo de `APP_SREnEspera`. Si ya filtra los congelados, el cruce es redundante pero inofensivo.
- La comparación exacta de `Referencia` con `generico` hereda la fragilidad de legacy (espacios, mayúsculas). Se replica a propósito, por paridad.
- SR-004 depende de que SR-002 no cambie: si SR-002 se corrige en `/qa`, SR-004 rebasa sobre ella.
