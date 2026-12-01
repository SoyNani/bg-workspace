# Plan · MH-001 · Malla horaria: crear un tipo de horario de diciembre sin día de descanso y marcar a los empleados con horas pendientes por compensar

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/MH-001-horario-diciembre.html` · **Aprobado:** 2026-11-30
> **Linaje:** `feature/MH-001` nace de `dev` por repo: `flutter/ConnectionAPI` → `origin/dev`, `flutter/MobileBaguer` → `origin/dev`. Tren: —.
> **Repos:** `flutter/ConnectionAPI`, `flutter/MobileBaguer` · **Depende de:** acceso de lectura a la base `pruebasbd` (definición de tablas y procedimientos `APP_MallaHoraria_*`)
> **Reparto:** una persona

## Restricciones

- Los tipos sin «Horario de diciembre» se comportan exactamente como hoy: mismo tope (jornada + extras), mismos descansos (1, o 2 con festivo), mismas extras y misma aprobación.
- Los parámetros salen de `api/malla-horaria/parametros` (HorasJornadaSemana, HorasExtraSemana); nada de 42, 44, 12 ni 8 fijo en el código, salvo el «+ 8» de diciembre, que es una constante con nombre en back y front.
- Las columnas nuevas son opcionales con valor por defecto: la app publicada hoy sigue funcionando contra el API nuevo.
- El DDL se escribe en `migracion.sql` en la raíz de la rama de `ConnectionAPI`, con la definición real de cada procedimiento leída de la base antes de modificarlo (sin acceso: parar la task, regla de `AGENTS.md` §Datos). No se ejecuta en PROD.
- Fuera: informe, compensatorio de enero, liquidación, `legacy`, corrección del cálculo de extras de los tipos normales (spec §4).
- `MobileBaguer`: `test/` está en `.gitignore`; cada test nuevo se agrega con `git add -f`.

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «Al crear un tipo de horario, el Jefe Inmediato puede marcar la casilla «Horario de diciembre». Al marcarla, se apagan «Horario especial» y «Horario con festivos», los 7 días quedan laborales y no se puede marcar descanso.» | T1 |
| «Un tipo de diciembre acepta entre la jornada y jornada + extras + 8 horas semanales (con 42/12: de 42 a 62 h) y siempre va al flujo de aprobación.» | T1 |
| «Las horas que pasan de jornada + extras se muestran en el chip «Diciembre · N h pendientes» y no como extras. El chip va cerrado por defecto, se despliega con la explicación al tocarlo y es de color cian.» | T1, T2 |
| «El chip aparece en la creación del tipo, en la aprobación y consulta de tipos (Jefe Superior y Jefe de Área) y en cada empleado de la malla que aprueba el Jefe Inmediato.» | T1, T2, T4 |
| «Un tipo de diciembre solo se asigna en semanas de domingo a sábado con al menos un día en diciembre. En una semana sin días de diciembre, los tipos de diciembre aparecen deshabilitados en la lista de tipos con la nota «Solo para semanas con días de diciembre» (D22).» | T3 |
| «Antes de aprobar la malla, el Jefe Inmediato ve una confirmación que dice que los empleados con tipo de diciembre quedan «Pendiente por compensatorio».» | T4 |
| «Cuando la malla aprobada baja al CRM, cada empleado con tipo de diciembre queda registrado como «Pendiente por compensatorio», con su asignación, tipo, semana, horas pendientes y fecha de aprobación.» | T4 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | Tipo de diciembre de 60 h creado desde la app, guardado con la bandera y pendiente de aprobación; 63 h y 41 h rechazados en front y back |
| 2 | T2, T3, T4 | T2 ∥ T3 ∥ T4 | Criterios 6 a 10 de spec §3 en el entorno de desarrollo |

---

### Task 1: Crear tipo de horario de diciembre
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** opus · regla de dominio con casos borde (tope, mínimo, descansos, exclusión)
**Qué entrega:** El Jefe Inmediato marca «Horario de diciembre» al crear un tipo: se apagan Horario especial y Festivos, los 7 días quedan laborales y el total se acepta entre la jornada y jornada + extras + 8. El tipo queda guardado con su bandera y pendiente de aprobación, y el formulario muestra el chip «Diciembre · N h pendientes».
**Files:**
- Modify: `migracion.sql` (create) — `ALTER` de la tabla de tipos de horario + `ALTER PROCEDURE` de `APP_MallaHoraria_TipoHorario_CrearNew` y del procedimiento que guarda los días (`..._CrearNew_Dia` / `..._ModificarNew_Dia`) con la regla de diciembre.
- Modify: `Application/DTOs/RRHH/MallaHoraria/MallaHorariaDTO.cs` — `EsHorarioDiciembre` en `CrearTipoHorarioRequestDTO` (revisar también el duplicado `Application/DTOs/MallaHoraria/MallaHorariaDTO.cs` y usar el que el controller referencia).
- Modify: `Application/Features/RRHH/MallaHoraria/Commands/CrearTipoHorarioCommand.cs`, `Domain/Interfaces/MallaHoraria/IMallaHorariaRepository.cs`, `Infrastructure/Persistence/Repositories/MallaHoraria/MallaHorariaRepository.cs` — pasar la bandera al procedimiento.
- Modify: `Domain/Entities/MallaHoraria/TipoHorarioEntity.cs` — `EsHorarioDiciembre`, `HorasPendientes`.
- Modify (front): `lib/presentation/modules/rh/malla_horaria/models/schedule_type.dart` (campo, `fromJson`/`toJson`, `validateCreation` con tope +8, 0 descansos y exclusión), `lib/data/malla_horaria/models/create_schedule_type_request.dart`, `lib/data/malla_horaria/models/schedule_type_with_days_api_model.dart`, `lib/presentation/modules/rh/malla_horaria/widgets/weekly_schedule_dialog.dart` (interruptor, apagado de especial/festivo y descanso, contador), `lib/presentation/modules/rh/malla_horaria/pages/schedule_creation_page.dart` (pasar la bandera y mensajes).
- Create (front): `lib/presentation/modules/rh/malla_horaria/widgets/december_schedule_chip.dart` — chip cerrado por defecto, desplegable, `AppColors.cyan400`, recibe horas pendientes.
**Contrato:**
- Tabla de tipos de horario (nombre real POR CONFIRMAR en la base): `EsHorarioDiciembre bit NOT NULL DEFAULT 0`.
- `POST api/malla-horaria/tipos-horario` body: `{ "nombreTipo": "Diciembre tienda 60h", "explicacion": "...", "bodega": "001", "esHorarioEspecial": false, "motivo": null, "vigencia": null, "esFestivo": false, "esHorarioDiciembre": true }`. Con `esHorarioDiciembre = true` y `esHorarioEspecial` o `esFestivo` = true → error de validación.
- Regla (back y front, misma fórmula): `tope = HorasJornadaSemana + HorasExtraSemana + 8`; `mínimo = HorasJornadaSemana`; descansos = 0; `horasPendientes = max(0, programadas − jornada − extras)`; `extrasMostradas = min(extras, max(0, programadas − jornada))`; el tipo de diciembre siempre queda pendiente de aprobación JS/JA.
- Dónde valida hoy el back el total semanal y los descansos: POR CONFIRMAR al leer los procedimientos; la regla de diciembre se aplica en ese mismo punto. Si hoy el back no valida, se agrega en el procedimiento que guarda los días al completar la semana.
**Costura de prueba:** `test/presentation/rh/malla_horaria/schedule_type_test.dart` (nuevo, `git add -f`) sobre `validateCreation` y el cálculo de pendientes/extras: 60 h → válido, 12 extras, 6 pendientes; 50 h → 8 extras, 0 pendientes; 63 h → `above_maximum`; 41 h → `below_minimum`; 1 descanso con diciembre → rechazo; tipo normal 60 h → `above_maximum`. Widget test del chip: cerrado muestra «Diciembre · 6 h pendientes», al tocar muestra la explicación. Back sin proyecto de tests: verificación por request.
**Verificación:** `flutter test test/presentation/rh/malla_horaria/`; contra `connectionapi-dev`: crear tipo de 60 h con la bandera → 200 y la fila con `EsHorarioDiciembre = 1` y pendiente de aprobación; con `esFestivo: true` → error; 63 h → error; pantalla de creación vista según la pestaña 1 del mockup.
- [ ] Hecha · evidencia: front en `e8b88838` (`flutter test test/presentation/rh/malla_horaria/` 22/22; revisión estándares y spec sin P0, P1 corregidos: tope 8 en pendientes, aviso y botón atenuado del mockup). Pendiente: back y SQL (sin BD), pantalla en dispositivo (R6). Decisión: el bloc también aplica la regla al modificar un tipo de diciembre. **Retrabajo pendiente por D23/D24/D25 (2026-12-01):** rediseñar el modal según el diseño «Nuevo» de la pestaña 1 del mockup (D25: Información, Tipo, resumen de horas pegado arriba al hacer scroll, y Semana en lista); pasar Especial y Festivos a una fila y Diciembre a tarjeta propia (pestaña 1 del mockup), y mostrar la tarjeta solo del 1 de noviembre al 3 de enero; agregar a la costura el caso 4 de enero → sin tarjeta, y 1 de nov y 3 de ene → con tarjeta (criterio 11).

### Task 2: Chip de diciembre en aprobación y consulta de tipos
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · pantalla y mapeo de campos
**Qué entrega:** El Jefe Superior y el Jefe de Área ven, en Aprobaciones y en Consultar tipos, el chip cerrado «Diciembre · N h pendientes» en los tipos de diciembre, y las horas extras de esos tipos ya no incluyen las pendientes.
**Files:**
- Modify: `migracion.sql` — `ALTER PROCEDURE APP_MallaHoraria_TipoHorario_New_Consultar` y `APP_MallaHoraria_Pendientes_Consulta`: devuelven `EsHorarioDiciembre` y `HorasPendientes`; para los tipos de diciembre, `HorasExtras` = `extrasMostradas` de T1.
- Modify: `Application/Features/RRHH/MallaHoraria/Queries/ConsultarTiposHorarioPorBodegaQuery.cs` (mapeo), `Queries/ConsultarPendientesAprobacionQuery.cs` y `PendienteAprobacionDTO` — los dos campos nuevos.
- Modify (front): `lib/presentation/modules/rh/malla_horaria/pages/approval_flow_page.dart` — chip en `_buildApprovalCard` y `_buildConsultCard` junto al badge actual; `_calculateOvertimeHours` respeta la regla de T1.
**Contrato:** `GET api/malla-horaria/bodegas/{bodega}/tipos-horario` agrega por tipo `"esHorarioDiciembre": true, "horasPendientes": 6, "horasExtras": 12` (con 60 h programadas, jornada 42 y extras 12). Tipos normales: `esHorarioDiciembre: false, horasPendientes: 0`, el resto sin cambios.
**Costura de prueba:** widget test en `test/presentation/rh/malla_horaria/approval_card_test.dart` (nuevo): un tipo de diciembre de 60 h pinta el chip con 6 h y extras 12; un tipo normal no pinta el chip.
**Verificación:** `flutter test`; `GET` de tipos contra `connectionapi-dev` con el tipo de T1 → campos esperados; pantalla de aprobación vista como JS y como JA según la pestaña 2 del mockup.
- [ ] Hecha · evidencia: front en `88bfcd7b` (malla 34/34; revisión sin P0, P1 corregidos: sin regresión si falta HorasExtraSemana, línea «Pendientes por compensar» en Consultar tipos). Decisiones: el `horasExtra` que se envía al aprobar un tipo de diciembre son las extras sin pendientes (D4/D7); «Modificar y aprobar» abre con la casilla del tipo. Pendiente: back y SQL (sin BD), pantalla en dispositivo (R6; posible salto de línea de «Pendientes por compensar» en teléfonos angostos).

### Task 3: Asignación del tipo de diciembre solo en semanas de diciembre
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** sonnet · regla de fechas acotada
**Qué entrega:** Al asignar un tipo de diciembre, el selector solo acepta semanas de domingo a sábado con al menos un día en diciembre; una semana inválida muestra el aviso dentro del selector y apaga «Confirmar». El back rechaza esas semanas aunque lleguen por otra vía.
**Files:**
- Modify: `migracion.sql` — `ALTER PROCEDURE APP_MallaHoraria_TipoHorario_Asignacion_Agregar` (y el de actualización que use `PUT asignacionesV2`): si el tipo es de diciembre y ningún día de `FechaDesde..FechaHasta` cae en diciembre → error con mensaje.
- Modify (front): `lib/presentation/modules/rh/malla_horaria/widgets/custom_week_picker.dart` — recibe si el tipo es de diciembre, valida la semana, aviso y «Confirmar» apagado; `lib/presentation/modules/rh/malla_horaria/pages/schedule_assignment_page.dart` — pasa el tipo al selector.
- Create (front): función pura de validación de semana (en el mismo widget o en `models/`), para poder probarla sola.
**Contrato:** `POST api/malla-horaria/asignacionesV2` body sin cambios (`[{ "idTipo": 120, "codigo": "1020304050", "fechaDesde": "2026-11-22", "fechaHasta": "2026-11-28", "bodega": "001" }]`); con tipo de diciembre responde error «La semana no tiene días de diciembre». Regla: válida si `mes(fechaDesde) = 12` o `mes(fechaHasta) = 12`.
**Costura de prueba:** `test/presentation/rh/malla_horaria/december_week_test.dart` (nuevo): 22–28 nov ✗, 29 nov–5 dic ✓, 20–26 dic ✓, 27 dic–2 ene ✓, 3–9 ene ✗; tipo normal: todas ✓.
**Verificación:** `flutter test`; `POST asignacionesV2` contra `connectionapi-dev` con 22–28 nov → error y con 29 nov–5 dic → OK; selector visto según la pestaña 3 del mockup.
- [ ] Hecha · evidencia: front en el commit «MH-001 T3 (front)» (malla 43/43). La revisión de spec encontró que el selector no conoce el tipo (la semana se elige antes) → D22: el aviso va en la lista de tipos y el selector queda como hoy. Cambiar la semana borra los tipos elegidos, así que no queda un tipo de diciembre en una semana inválida. Pendiente: back y SQL (sin BD), pantalla en dispositivo (R6).

### Task 4: Marca «Pendiente por compensatorio» al aprobar la malla
**Repo:** `flutter/ConnectionAPI`, `flutter/MobileBaguer`
**Bloqueada por:** T1
**Ejecutor:** opus · transacción con CRM y regla de dominio
**Qué entrega:** En la malla que aprueba el Jefe Inmediato, cada empleado con tipo de diciembre muestra el chip con sus horas pendientes, y antes de aprobar aparece una confirmación que los nombra. Cuando la malla baja bien al CRM, cada uno queda registrado como «Pendiente por compensatorio», sin día de descanso generado; si falla, no queda marca.
**Files:**
- Modify: `migracion.sql` — tabla nueva y `ALTER PROCEDURE APP_MallaHoraria_TipoHorario_Asignacion_AprobarMallaV2` (registra la marca en la misma transacción, después del envío al CRM; no genera descanso para tipos de diciembre) y `APP_MallaHoraria_TipoHorario_Asignacion_Consultar` (devuelve `EsHorarioDiciembre` y `HorasPendientes` por asignación).
- Modify: `Domain/Entities/MallaHoraria/AsignacionTipoHorarioEntity.cs` y su DTO — los dos campos. El controller de `aprobar-mallaV2` no cambia su firma.
- Modify (front): `lib/presentation/modules/rh/malla_horaria/widgets/assignment_confirmation_dialog.dart` — chip por empleado; confirmación previa al aprobar con la lista de empleados de diciembre; mensaje de éxito; `schedule_assignment_page.dart` y el modelo de asignación del front — los dos campos.
**Contrato:**
```sql
CREATE TABLE APP_MallaHoraria_PendienteCompensatorio (
  IdPendiente      INT IDENTITY PRIMARY KEY,
  IdAsignacion     INT NOT NULL UNIQUE,   -- tipo igual al Id de la tabla de asignaciones (POR CONFIRMAR)
  IdTipo           INT NOT NULL,
  Codigo           VARCHAR(20) NOT NULL,  -- mismo tipo que el código de empleado de la asignación
  Bodega           VARCHAR(10) NOT NULL,
  FechaDesde       DATE NOT NULL,
  FechaHasta       DATE NOT NULL,
  HorasPendientes  DECIMAL(5,2) NOT NULL, -- puede ser 0 (D14)
  FechaAprobacion  DATETIME NOT NULL,
  UsuarioAprueba   VARCHAR(50) NOT NULL
);
```
Una fila por asignación aprobada con tipo de diciembre; reaprobar no duplica (`UNIQUE`). `POST api/malla-horaria/aprobar-mallaV2` body y respuesta sin cambios (`{ "fechaDesde": "2026-12-20", "fechaHasta": "2026-12-26", "bodega": "001" }`). Si el CRM se llama fuera del procedimiento (POR CONFIRMAR al leerlo), la marca se escribe solo tras la respuesta exitosa.
**Costura de prueba:** widget test en `test/presentation/rh/malla_horaria/approve_malla_dialog_test.dart` (nuevo): con un empleado de diciembre (6 h) y uno normal, la confirmación nombra solo al primero y el chip aparece solo en su fila. Back: query de verificación.
**Verificación:** contra la base de desarrollo, aprobar una malla con un empleado de diciembre de 60 h y uno normal → `SELECT * FROM APP_MallaHoraria_PendienteCompensatorio WHERE FechaDesde = '2026-12-20'` devuelve una fila con 6 h; ese empleado no tiene descanso generado esa semana; con fallo simulado del CRM → 0 filas. Diálogo visto según la pestaña 4 del mockup.
- [ ] Hecha · evidencia: front en `d5437562` (malla 58/58; suite 384/385, el único rojo es la guardia de estilos por archivos fuera de malla, previo). Revisión sin P0; P1 corregidos: «Malla aprobada» solo con respuesta exitosa del API, timeout sin afirmar que nadie quedó marcado. Decisiones: en `dev` «Asignar Malla» aprueba directo (sin diálogo desde `cb08bfd1`); el diálogo con confirmación se muestra solo si el JI tiene empleados de diciembre. Si se aborta la aprobación porque falló el guardado previo, ahora es error también para mallas sin diciembre (antes, falso éxito). Línea base de estilos bajada en dos páginas. Pendiente: back, SQL y tabla (sin BD), pantalla en dispositivo (R6).

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-MH-001-0 | Habilitar acceso de lectura a `pruebasbd` para el agente (y llenar `AGENTS.md` §Datos «Cómo consultar») | arquitecta | antes de `/implementar` |
| OPS-MH-001-1 | Aplicar `migracion.sql` en la base antes de publicar `ConnectionAPI`; luego publicar la app. Antes del 1 de diciembre de 2026 | quien despliega | antes |

## Riesgos residuales

- Sin la definición real de los procedimientos no se sabe dónde valida hoy el back el total semanal ni si el CRM se llama dentro de `AprobarMallaV2`; T1 y T4 lo resuelven al leerlos y paran si contradicen el contrato.
- El cálculo de extras de los procedimientos ya está marcado como dudoso (`BACKEND_HORASEXTRAS_BUG.md`); los tipos de diciembre heredan esa base y solo cambian la parte por encima de jornada + extras.
- El plazo (1 de diciembre de 2026) no deja margen para `/auditoria` completa antes de la primera semana válida; la semana del 29 nov–5 dic puede quedar sin poderse asignar.
- `MobileBaguer` está hoy en `feature/unificar-permisos` y tiene ramas locales de malla fuera de `origin/dev` (`fix-malla`, `merge-contActivacion-malla`): el worktree sale de `origin/dev` y no las incluye.
