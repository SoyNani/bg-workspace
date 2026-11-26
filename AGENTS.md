# AGENTS.md — Memoria del ecosistema AppBaguer

> Memoria persistente del workspace. Leer completa al inicio de cada sesión.
> Lo que aplica a un solo repo vive en `repos/{repo}/AGENTS.md`, no aquí.
> Pendiente de confirmar: busca `POR CONFIRMAR` y `{{` en este archivo.

---

## Idioma

Interacción, documentos y comentarios en **español de Colombia** (tú, nunca voseo), con tildes y signos de apertura. Código y commits sin tildes. Títulos de REQ: **«Dónde: qué se ajusta y para qué»**, de modo que alguien sin contexto entienda el problema y la solución. Una sola línea con palabras simples, sin metáforas ni frases rebuscadas.

## Principios

- **Simple primero.** El cambio más pequeño que resuelve el problema. Impacto mínimo.
- **Causa raíz.** Sin parches temporales. Estándar de desarrollador senior.
- **Evidencia antes de afirmar.** Nada se declara hecho, verificado o existente sin haberlo comprobado en esta sesión.
- **Una fase por sesión.** Cada flujo termina escribiendo `corte.md` y recomendando sesión nueva. El agente no arranca la fase siguiente por su cuenta. Cierre, presupuesto de 150 mil tokens y desempate: `docs/metodologia/flujos/_convenciones.md`.
- **El orquestador delega la lectura.** Exploración de código, antecedentes, diffs y consultas amplias van por subagente que devuelve la conclusión en pocas líneas. El orquestador no abre specs de otros REQ ni archivos grandes por sí mismo.

---

## Células

Una célula agrupa los repos de un producto o app: uno solo o varios (por ejemplo, su back y su front). Cada repo vive en `repos/{celula}/{nombre}/`, es de tipo **front** o **back**, y en todo el método se nombra `{celula}/{nombre}`, también si es el único de su célula. Esta sección es el inventario: un agente nuevo debe entender aquí qué tiene cada célula sin abrirla. Convenciones, pruebas y trampas están en `repos/{repo}/AGENTS.md`; si no existe, crearlo con `/doc-contexto {repo}` antes de tocarlo.

| Repo | Tipo | Stack | Rol | Rama principal | Modificable |
|---|---|---|---|---|---|
| `legacy/App` | front | Xamarin.Forms, C# (Android e iOS) | App móvil legacy | `main` | Sí |
| `legacy/ApiBaguer` | back | ASP.NET MVC 5 + Web API 2, .NET Framework 4.6.1 | API de la app legacy | `dev` | Sí |
| `flutter/MobileBaguer` | front | Flutter, Dart ^3.7.2 | Migración de la app legacy a Flutter | `dev` | Sí |
| `flutter/ConnectionAPI` | back | ASP.NET Core, .NET 8 | API de la app Flutter | `dev` | Sí |
| `quac/app-quac-v2` | front | Flutter 3.38.9 (fvm), Dart ^3.10 | App QUAC v2 para clientes de crédito | `develop` | Sí |

Una ficha por célula, máximo 12 líneas. La crea o actualiza `/doc-contexto {celula}`; lo no verificado queda `POR CONFIRMAR`.

`legacy` y `flutter` tienen funcionalidades similares: `flutter` es la migración de `legacy`. Antes de cambiar una funcionalidad, revisar si también existe en la otra célula. `quac` es otro producto (clientes de crédito) con su propio backend.

### `legacy`

- **Qué es:** la app móvil original de Baguer y su API. Rutero, inventario, CEDI y WMS, auditorías, cupo, gastos, RR. HH., cartera y ecommerce.
- **Repos:** `App` (317 pantallas aprox., versión 1.9.43 según `Constantes.cs`) · `ApiBaguer` (131 controladores aprox.; rutero, crédito, nómina, estadísticas, producción, marketplace, mensajería).
- **Arquitectura:** `App` es MVVM con code-behind: Pages XAML → ViewModel → Services (`HttpService<T>`) → SQLite. `ApiBaguer` va Controllers → Form → Repository → Persistencia, y gran parte de la lógica está en procedimientos `APP_*`.
- **Expone:** `ApiBaguer` publica rutas `modulo/accion` en JSON con JWT. No hay autorización global: cada acción llama a `Helper.Autorizado`.
- **Consume:** `App` usa `api.appbaguer.com.co` (respaldo `apibk` y `apibk2`, desarrollo `apidev`), failover, OneSignal y Google Vision. `ApiBaguer` llama a `flutter/ConnectionAPI` y a pasarelas, centrales de riesgo, transportadoras, Mercado Libre, Infobip y Azure Blob.
- **Datos:** `App` guarda en SQLite local (`supervisordb.db3`). `ApiBaguer` usa las bases de §Datos con FluentNHibernate, Dapper y ADO.NET. Entity Framework está en `packages.config` pero no se usa.
- **Infraestructura:** `ApiBaguer` en IIS, publicado por sistema de archivos a `D:\Publicaciones\ApiBaguer`. `App` se distribuye por enlaces del propio API; si también va por tiendas: POR CONFIRMAR.
- **Trampa:** los `.csproj` de `Supervisor`, `Supervisor.Android` y `Supervisor.iOS` están en `.gitignore`, se borraron en el commit `959c59fc` y no están en disco, aunque `Supervisor.sln` los referencia: `App` no compila tal cual.

### `flutter`

- **Qué es:** la migración de la app legacy a Flutter, con su API nueva. Dos variantes: empresa («Baguer», `main.dart`) y vendedor («Baguer FactuYa», `main_vendedor.dart`, con POS y facturación).
- **Repos:** `MobileBaguer` (Android e iOS; módulos de cartera, CEDI, WMS, RR. HH., rutero, ventas, Taskmania y otros) · `ConnectionAPI` (Auth, Gastos, Taskmania, CEDI y WMS, Producto, POS, Estadísticas, RR. HH., Producción y otros).
- **Arquitectura:** `MobileBaguer` es Clean Architecture con BLoC/Cubit, GetIt, GoRouter y Dio; Riverpod está declarado, pero su uso real: POR CONFIRMAR. `ConnectionAPI` es Clean Architecture en 4 capas con CQRS (MediatR) y Dapper, sobre todo con procedimientos `APP_*`, `KCRM_*` y `SP_*`.
- **Expone:** `ConnectionAPI` publica REST con Swagger v1 y v2, hub SignalR `/hubs/approval-notification` y JWT HS256, con rate limit por IP.
- **Consume:** `MobileBaguer` usa `connection.baguer.app` (principal, `ConnectionAPI`), `apiquac-az.baguer.app` (repo que la sirve: POR CONFIRMAR) y `apibaguer.azurewebsites.net` (cupo extra, sin failover). `apifailover.baguer.app` responde el dominio activo. También Firebase, Infobip, Credibanco y `api.quac.co`. `ConnectionAPI` llama a la API legacy, a Infobip, a SMTP Zoho y a FCM.
- **Datos:** `ConnectionAPI` usa las bases de §Datos. `MobileBaguer` no tiene esquema propio: los datos viven en las API.
- **Interfaz:** Material, solo tema oscuro, fuente Poppins, paleta `AppColors`. Se valida en anchos de teléfono.
- **Infraestructura:** `ConnectionAPI` publica `linux-x64` al servidor `192.168.31.108` con los servicios `connectionapi` (puerto 5015) y `connectionapi-dev` (5016). También hay guía de IIS; cuál está vigente: POR CONFIRMAR.
- **Trampa:** el `.gitignore` de `MobileBaguer` ignora `AGENTS.md` (línea 81): no llega a los worktrees. Leerlo siempre desde `repos/flutter/MobileBaguer/AGENTS.md`.

### `quac`

- **Qué es:** app móvil QUAC v2 para clientes con crédito QUAC (login con antifraude, Home con clave TOTP, cartera, pagos, Quac+, tab Más server-driven, push, registro). Reemplaza `app-qac` con el mismo `applicationId`. Proyecto **AQ** (`docs/proyectos/AQ-app-quac-v2/`), REQ `AQ-###`.
- **Repos:** `app-quac-v2` (Android e iOS, `app_quac_v2` v4.1.0+60). Su backend `api-quac-v2` no está en este workspace. Detalle en su `AGENTS.md` (hoy solo en `feature/AQ-017-certificados` hasta su merge a `develop`).
- **Arquitectura:** feature-first (`data/domain/presentation/routing`) con Riverpod 2 manual, go_router (shell de 5 tabs) y un único `dioProvider` con interceptores TraceId → AuthToken → AppVersion → Logging → Retry. Sin codegen (ADR-014).
- **Consume:** solo `api-quac-v2` (`Env.apiBaseUrl`; por defecto `testapi-v2.porcuotas.app/api`), fachada de `api-pagos-quac` y del CRM. También Sentry, OneSignal y Mercado Pago (MethodChannel). Configuración por `--dart-define-from-file=env.json` (plantilla `env.example.json`, no versionado).
- **Pruebas y CI:** 146 archivos de test (~1.400 casos). `ci.yml` corre format, `flutter analyze`, `custom_lint` y `flutter test` con Flutter 3.38.9. Línea base local: POR CONFIRMAR.
- **Trampa:** README y docs dicen Flutter 3.27; se usa 3.38.9, siempre con `fvm`. Cualquier 401 del `dioProvider` cierra la sesión. El CI escucha `master`, pero la rama real es `main`. Ramas: `develop` (por defecto), `main`, `release/*`.

## Arquitectura general

```
Usuarios --> [legacy/App] --------HTTP--> [legacy/ApiBaguer] -------+
                                               |  ^                 |
                                               v  |                 v
Usuarios --> [flutter/MobileBaguer] --HTTP--> [flutter/ConnectionAPI] --> SQL Server compartido
                        |                                                 (pruebasbd, K2Baguer)
                        +--> apiquac-az.baguer.app · apibaguer.azurewebsites.net
```

- Las dos células **comparten base de datos** y sus API se llaman entre sí, así que no son independientes: un cambio de tabla o de procedimiento afecta a las dos. Revisar siempre el impacto en la otra célula.
- Hasta cuándo convive `legacy` con `flutter`: POR CONFIRMAR.

---

## Infraestructura

| Entorno | Dónde corre | URL o acceso | Quién despliega |
|---|---|---|---|
| PROD | `ConnectionAPI`: Linux `192.168.31.108`, servicio `connectionapi`. `ApiBaguer`: IIS | `connection.baguer.app` · `api.appbaguer.com.co` | {{…}} |
| DEV | `ConnectionAPI`: mismo servidor, servicio `connectionapi-dev`. `ApiBaguer`: {{…}} | `apidev.appbaguer.com.co` | {{…}} |

- **CI/CD:** no hay. `ConnectionAPI` publica con perfiles `LinuxDev` y `LinuxProd`, que llaman a un `deploy.ps1` que no está en el repo. `ApiBaguer` publica por sistema de archivos.
- **Secretos:** hoy hay credenciales versionadas en `legacy/ApiBaguer` (`Web.config`, `Helpers/Constantes.cs`) y `flutter/ConnectionAPI` (`appsettings.json`, `fcm-credentials.json`). Nunca copiarlas a `docs/`, a un REQ ni a un chat.
- **Observabilidad:** `ConnectionAPI` escribe a consola; Serilog está instalado pero no se usa. Dónde se miran los logs: {{…}}
- **Servicios externos:** el detalle por repo está en su `AGENTS.md`, sección «Integraciones externas».

## Datos

| Base | Servidor | Usan | Qué tiene |
|---|---|---|---|
| `pruebasbd` | `192.168.31.63` | `legacy/ApiBaguer`, `flutter/ConnectionAPI` | Base principal: tablas `APP_*` y `KCRM_*`, y sus procedimientos |
| `K2Baguer` | `192.168.31.63` | `legacy/ApiBaguer`, `flutter/ConnectionAPI` | Taskmania |
| `pruebasbd` | `192.168.31.119` | `flutter/ConnectionAPI` (Development) | Copia de desarrollo: POR CONFIRMAR |
| `BAGUER`, `DYS`, `SIRIA` | `192.168.200.33` | `legacy/ApiBaguer` (reportes) | Empresa y Siria |
| `ocsweb` (MySQL) | `192.168.200.25` | `legacy/ApiBaguer` | Inventario de equipos: POR CONFIRMAR |

Esto es lo que dice la configuración de los repos. `appsettings.Production.json` no define conexiones, así que la cadena real de producción y si `192.168.31.63` es PROD: POR CONFIRMAR. Mientras no se confirme, tratar `192.168.31.63` como PROD.

**Cómo consultar:** {{comando exacto o MCP con un usuario de solo lectura. Las credenciales de los repos no se usan para esto; la credencial del agente vive fuera del repo.}}

**Reglas.** PROD es solo lectura salvo instrucción explícita. Antes de afirmar una tabla o columna, leer su definición real. Si la conexión falla: primera línea «Acceso a datos caído: actívalo para {qué se iba a verificar}», parar la task que lo necesita, no inventar el esquema, dejar el punto exacto de reanudación.

---

## Cómo se trabaja

Metodología spec-driven. **Fuente de verdad: los contratos de fase en `docs/metodologia/flujos/`**, agnósticos al harness. Los comandos de `.claude/commands/` son adaptadores delgados.

| Flujo | Produce |
|---|---|
| `/roadmap {PREFIJO} {qué}` | `docs/proyectos/{PREFIJO}-{slug}/roadmap.md`: los REQ que resuelven una épica, en orden, con linaje |
| `/iniciar {ID} {idea}` | `brainstorming.md` → `spec.md` (+ mockup si hay UI). Si descubre que son varios REQ, propone roadmap |
| `/planear {ID}` | `plan.md` con tasks verticales y bloqueos + `ficha.md` para el tracker |
| `/implementar {ID}` | worktree `feature/{ID}` desde la base del linaje, código verificado, `[x]` con evidencia |
| `/auditoria {ID}` | `auditoria.md` con veredicto; panel según el diff |
| `/post-auditoria` / `/re-auditoria` | correcciones y verificación hasta APPROVED |
| `/qa {ID}` | `qa.md` para el developer; cierre documental |
| `/fix {ID}` | ajuste post-entrega ≤ 3 archivos sin lógica nueva |
| `/retomar {ID}` | lee `corte.md`, spec y plan; dice la fase y el siguiente paso |
| `/mockup {ID}` | contrato de interfaz en `docs/mockups/` |
| `/doc-contexto {celula o repo} [módulo]` | `AGENTS.md` de cada repo y la ficha de la célula aquí, o mapa en `docs/contexto/` |

**Dentro de una fase** el plan ya existe: es el contrato más `plan.md`. No usar el modo plan del harness ni pedir segunda aprobación. Si un supuesto resulta falso (columna inexistente, contrato distinto): parar esa task, reportar, proponer. Un test rojo o un lint se arregla, no se reporta.

**Fuera de un REQ.** Una petición directa (consulta, exploración, bug técnico claro, documento puntual) se ejecuta de inmediato con los principios; no se crea REQ ni se pide ID. Si el cambio resulta funcional o de negocio, terminar lo pedido y sugerir `/iniciar` al final. Siempre aplican: PROD solo lectura, no mergear a la rama destino, reportar antes de arreglar si el bug es de datos o de negocio.

**Verificación.** Nunca marcar `[x]` sin demostrarlo: tests corridos, query ejecutada, pantalla vista. «¿Un staff engineer aprobaría esto?» antes de presentarlo.

---

## Aprendizaje

Tras una corrección del arquitecto que revele un patrón reutilizable, la lección se escribe **donde se carga sola**, nunca en un archivo aparte:

| La lección es de… | Va a… |
|---|---|
| Un repo (toolchain, pruebas, trampa de framework) | `repos/{repo}/AGENTS.md`, sección «Trampas» |
| Un módulo o dominio (regla de negocio, término, tabla) | `docs/contexto/{MÓDULO}.md` o el `GLOSSARY.md` del proyecto |
| El proceso (cómo auditar, cómo preguntar, qué no reabrir) | El contrato de la fase donde ocurrió |
| Una decisión que condiciona a varios REQ | `GLOSSARY.md` como ADR fechado |

## Archivos de seguimiento

- `{REQ_PATH}/` → `brainstorming.md`, `spec.md`, `plan.md`, `ficha.md`, `auditoria.md`, `qa.md`, `corte.md`
- `docs/proyectos/{PREFIJO}-{slug}/` → `roadmap.md` (+ `GLOSSARY.md` cuando aparece la primera decisión transversal)
- `docs/contexto/` → mapas de módulo y `GLOSSARY.md` del ecosistema (glosario + ADRs)
- `docs/requirements/INDICE.md` → generado por `bin/metodologia-indice.sh`
- `docs/mockups/` → contrato de interfaz

## Git del workspace

El repo git es la **raíz del workspace**: método, `docs/` y configuración de los agentes. Los repos viven en `repos/{repo}` y los worktrees en `worktrees/{ID}/{repo}`, con `{repo}` = `{celula}/{nombre}`; las dos carpetas están ignoradas y cada repo se clona aparte (`bin/instalar.sh`). Los artefactos del REQ se commitean en la raíz al cerrar la fase, en silencio (una línea al final del reporte), y se hace `push` fast-forward para que el equipo los vea; `git pull` al empezar la sesión. El código va siempre en `feature/{ID}` de su repo, nunca a la rama destino. Sin `--force`, sin `reset --hard`.

## Roles

El arquitecto hace `/roadmap`, `/iniciar` y `/planear`; el developer toma el REQ y hace `/retomar` → `/implementar` → `/auditoria` → `/post-auditoria` → `/re-auditoria` → `/qa` → PR. `/fix` lo hace quien tenga el REQ. **Un REQ tiene un dueño a la vez** y `corte.md` es el punto de entrega entre personas. Guía de instalación y uso: `README.md`.
