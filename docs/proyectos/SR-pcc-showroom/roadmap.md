# SR · Migración de las pantallas PCC del menú ShowRoom a Flutter

> **Creado:** 2026-11-09 por `/roadmap` · **Fuente:** Laura Lopez, `/roadmap SR-01`: «Necesito que analices cómo está construido el módulo de PCC Corte en la app legacy de Xamarin con su implementación en front App y backend ApiBaguer, y que esa misma lógica te la lleves a mi app de Flutter mobileBaguer y mi backend de connectionAPI […] el código en la base de datos del módulo va a ser PCC_COR y estará dentro del módulo de Producto». En la entrevista el alcance quedó en PCC Corte y PCC Op por Cerrar.

## Objetivo

Hoy, «PCC Corte» y «PCC Op por Cerrar» solo existen en el menú ShowRoom de la app legacy (`legacy/App` + `legacy/ApiBaguer`). Al cierre, las dos existen en MobileBaguer, dentro del módulo Producto, con la misma lógica, y su API está en ConnectionAPI. Son para los usuarios de la variante empresa que hoy las consultan en legacy. Mapa del terreno: `docs/contexto/PCC_COR.md` y `docs/contexto/PCC.md`.

**Resultado al cierre:** un usuario con permiso abre Producto en MobileBaguer y consulta Producciones en Corte (abiertos y cerrados) y PCC Op por Cerrar con los mismos datos que muestra legacy para los mismos filtros.

**Restricciones duras:**
- `legacy/App` y `legacy/ApiBaguer` no se tocan: siguen vivas en paralelo.
- Se reusan los SP y tablas de legacy sin modificarlos (ADR-001).
- Paridad: los mismos pasos, campos, validaciones y cálculos, con la interfaz de MobileBaguer (tema oscuro, `AppColors`, Poppins). No se agregan funciones nuevas.
- En ConnectionAPI, la skill `dotnet-sp-endpoint` (`repos/flutter/ConnectionAPI/.agents/skills/`) con Clean Architecture + CQRS + MediatR + Dapper. En MobileBaguer, capas domain, data y presentation.

**Fuera de alcance por ahora:** Inventario producción, Estadísticas, brechas de Tracking, Insumos Corte y SIPO. Cierres OP entró el 2026-11-10 como SR-003 y «En espera» (`ENES`) entró como SR-004 (ver Estado).

## REQs, en orden de ejecución

### SR-001 · Producto: migrar la consulta de Producciones en Corte (PCC_COR) de la app legacy a Flutter
- **Nace de:** `dev` (en los dos repos)
- **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
- **Entrega:** en Producto aparece «PCC Corte» (código `PCC_COR`). Lista los proyectos en corte abiertos al entrar y los cerrados por rango de fechas, con las mismas tarjetas y el mismo total que legacy (`APP_SRPCCCorte`, `APP_SRPCCCorteCerrado`).
- **Incógnitas anotadas:**
  - Los cuerpos de los SP no están en ningún repo: hay que confirmar los tipos reales (`UnidadesCortar` y `DiasEncorte` llegan como texto) y qué significa abierto o cerrado.
  - Cómo se da de alta `PCC_COR` como submódulo y permiso en la BD, y si se relaciona con el código legacy `PCCC`.
  - Si el endpoint nuevo valida el permiso o solo el token, como en legacy.

### SR-002 · Producto: migrar la consulta de PCC Op por Cerrar de la app legacy a Flutter
- **Nace de:** SR-001
- **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
- **Entrega:** en Producto aparece «PCC Op por Cerrar». Consulta las OP por cerrar y su resumen con los filtros de fecha, marca, género y tipo de prenda, como en legacy (`APP_SRCerrarOP`, `APP_SRCerrarOPResumen`).
- **Incógnitas anotadas:**
  - En legacy el informe es una vista Razor (`ShowRoom/InformePCC`) y no JSON, y no está confirmado que se abra en un WebView. Hay que decidir si en Flutter se dibuja nativo con un endpoint JSON.
  - Falta definir el código del submódulo (patrón `PCC_XXX`) y su alta en la BD.
  - Falta revisar el endpoint de filtros (`ShowRoom/FiltrosPccOp`) y su SP.

### SR-003 · PCC: rediseñar Cierres OP (OP_CRR) con el lenguaje de PCC Op por Cerrar y paridad con legacy
- **Nace de:** `dev` (decisión de la arquitecta; no viaja en el tren SR-001 → SR-002)
- **Repos:** `flutter/MobileBaguer`; `flutter/ConnectionAPI` solo si una brecha lo exige
- **Entrega:** Cierres OP sigue en el módulo PCC con `OP_CRR` (ADR-003), con el diseño de PCC Op por Cerrar: filtros que se pliegan, icono de filtros en el AppBar, «N OP encontradas» compacto y tarjetas con foto, costos y acciones Auditado y NotiTarea. «Hasta» acepta fechas futuras. Paridad con legacy (`CIOP`): NotiTarea funciona, permisos `COP1` (filtro y botón Auditado) y `COP2` (NotiTarea), y «La fecha inicial no debe ser menor». Auditar y NotiTarea pasan por domain/data y bloc. Sin archivos barril: se borra `cierre_op_exports.dart`. Mapa: `docs/contexto/PCC.md` §3.
- **Incógnitas anotadas:**
  - Cómo valida Flutter `COP1`/`COP2` (legacy usa `PAGE_VALIDAR_PERMISO` y `ViewBag` del servidor) y si eso exige un endpoint en ConnectionAPI.
  - Ruta real del parámetro `UsuarioAsignaTareaCierreOP` (`GET api/Utils/parametro?nombreParametro=`) y el `id` del usuario en Taskmania (legacy 4113, Flutter 0).
  - Si `APP_SRCierresOPRevision` alterna el estado o solo marca auditado.
  - Valores por defecto: legacy usa hoy–hoy y `**TODAS**`; Flutter usa últimos 30 días y obliga a elegir filtros.
  - El campo Muestras de legacy no se ve en la tarjeta Flutter.
  - Si la pantalla reusa los widgets compartidos de SR-002 (selector con búsqueda), que no están en `dev`.
- **Riesgo:** SR-002 ya modificó `cierre_op_page.dart` (selector compartido). Como SR-003 nace de `dev`, el que se integre segundo resuelve el conflicto.

### SR-004 · Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter
- **Nace de:** SR-002, en el tren. MobileBaguer arranca desde `feature/SR-002`. ConnectionAPI arranca desde `dev`, que ya tiene SR-002.
- **Repos:** `flutter/ConnectionAPI` y `flutter/MobileBaguer`.
- **Entrega:** en Producto aparece «En espera» (código `PCC_ESP`). Filtra por Marca, Género y Tipo de espera (Congelado o Zona Franca) y muestra una tarjeta por referencia con foto, Stock, «Stock tienda» con los días de traslado, Referencia, Marca y Nombre, como legacy (`APP_SREnEspera`). Con «Congelado», solo deja las referencias que trae `SBERP_WMSCongelados`. Es solo lectura. Mapa: `docs/contexto/ENES.md`. Plantilla cercana: Menos Vendido, ya migrado.
- **Incógnitas anotadas:**
  - El cuerpo de `APP_SREnEspera`, y si ya filtra los congelados o hay que cruzar en ConnectionAPI como legacy, sin tocar los SP (ADR-001).
  - Si `SBERP_WMSCongelados` vive en la conexión por defecto de ConnectionAPI.
  - Si `APP_Genero` trae `**TODAS**`. En legacy, Género y Tipo de espera son obligatorios y Marca arranca en `**TODAS**`.
  - Los tipos reales: `Stock` y `StockTienda` llegan como texto, y `StockTienda` vale «Si» o «No».
  - La forma de la pantalla, que se decide en `/iniciar`. La referencia es el diseño de PCC Op por Cerrar (filtros plegables).
  - Alta del submódulo `PCC_ESP` en la BD, que hace la arquitecta.


## Estado

| REQ | Fase | Fecha | Punta del tren |
|---|---|---|---|
| SR-001 | implementación (verificaciones pendientes) | 2026-11-09 | no |
| SR-002 | re-auditoría APPROVED (QA pendiente) | 2026-11-09 | no (SR-004 nace de su rama) |
| SR-003 | implementación (T1–T6 con código, verificaciones pendientes) | 2026-11-10 | no (fuera del tren, nace de `dev`) |
| SR-004 | implementación (T1–T4 con código, verificaciones pendientes, push pendiente) | 2026-11-10 | sí |

**Replaneo 2026-11-10** (`/roadmap SR-003`): entra Cierres OP, antes fuera de alcance por existir ya como `OP_CRR`. Motivo: a la arquitecta no le gusta el diseño y «Hasta» no deja consultar fechas futuras; el reconocimiento encontró además brechas de paridad con legacy. ADR-003.

*Cada fase actualiza solo su fila. «Punta del tren» marca el REQ cuya rama contiene a todos los anteriores sin desplegar.*

**Ajuste 2026-11-10** (`/iniciar SR-003`, D8): SR-003 quedó solo en diseño, «Hasta» con fechas futuras y «Todas». Quedan como deuda de Cierres OP, para un REQ futuro: los permisos `COP1`/`COP2`, la ruta del parámetro de Notitarea, la validación desde ≤ hasta y el paso de Auditar y Notitarea a usecase y repositorio.

**Replaneo 2026-11-10** (`/roadmap SR-004`): entra «En espera» (`ENES`), antes anotado como el siguiente del menú ShowRoom. Es un REQ, en el tren después de SR-002, con el código `PCC_ESP`. SR-004 queda como punta del tren.
