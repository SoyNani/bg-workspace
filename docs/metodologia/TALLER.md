# Taller: montar un workspace antes del primer REQ (Paso 0)

Las fases del ciclo (`/iniciar` … `/re-auditoria`) **asumen** que el agente puede leer de dónde viene el negocio: los repos de cada célula, sus mapas y los datos. Ninguna fase lo construye. Esto se monta **una vez por proyecto**, lo hace el arquitecto, y se revisa cuando entra una célula o un repo nuevo o cambia el acceso a datos.

Si falta una pieza, el síntoma es siempre el mismo: la entrevista de `/iniciar` pregunta cosas que el código ya responde, o afirma cosas que no verificó.

---

## Lista de montaje

| # | Pieza | Qué debe quedar | Cómo se crea |
|---|---|---|---|
| 1 | **Workspace** | Una carpeta por proyecto, copiada de esta plantilla, con su propio `git init`. | `README.md` §Crear un proyecto. |
| 2 | **Repos clonados** | Cada uno en `repos/{celula}/{nombre}`, con sus dependencias instaladas y su `.env` local apuntando a DEV, nunca a PROD. | `celulas.conf` y `bin/instalar.sh`. |
| 3 | **`AGENTS.md` de la raíz** | Inventario de células, arquitectura, infraestructura, datos y reglas. Se carga completo en cada sesión: **máximo 200 líneas**. Si se pasa, se recortan las fichas y el detalle se queda en cada repo. | **A mano con el agente**: `grep -n '{{' AGENTS.md` lista lo pendiente. Las fichas las llena `/doc-contexto`. |
| 4 | **`AGENTS.md` de cada repo** | Cómo se trabaja en él: rama principal, estructura, convenciones, cómo correr pruebas, trampas, deploy. Unas 50 líneas. **Commiteado en el repo**, para que cada clon y cada worktree lo traiga, con su `CLAUDE.md` puntero. | **`/doc-contexto {celula}`**, que cubre todos sus repos. Revisar lo marcado `POR CONFIRMAR` antes de commitear. |
| 5 | **Acceso a datos** | **Solo lectura**, con la credencial fuera del repo. El comando exacto queda en `AGENTS.md` §Datos. Si usa MCP, va en `.mcp.json` con variables de entorno. Sin base propia, la sección lo dice. | El DBA crea el usuario; el arquitecto documenta el comando. Ver apéndice B para SQL Server. |
| 6 | **Glosario y decisiones** | `docs/contexto/GLOSSARY.md`: los términos del negocio que un agente nuevo no puede adivinar y las decisiones de arquitectura (ADR) ya tomadas. Diez términos bastan para arrancar; crece con cada `/iniciar`. | A mano, con la plantilla `docs/templates/GLOSSARY.md`. |
| 7 | **Mapas por módulo** | `docs/contexto/{MÓDULO}.md` solo para los módulos opacos que el primer REQ va a tocar. El resto se crea cuando un REQ lo necesite. | `/doc-contexto {repo} {módulo}`. |
| 8 | **Verificación del taller** | Ver abajo. | Una sesión de prueba. |

---

## Agregar una célula o un repo

1. Agregar cada repo a `celulas.conf` y correr `bin/instalar.sh`.
2. Agregar una fila por repo en `AGENTS.md` §Células, con tipo y rama principal.
3. Correr `/doc-contexto {celula}`: escribe el `AGENTS.md` de cada repo y la ficha en la raíz.
4. Si cambia cómo se conectan las células, actualizar §Arquitectura general, §Infraestructura y §Datos.

Hay dos `AGENTS.md` con distinto origen. El de cada repo lo escribe el agente explorando el código real; su sección *Trampas* arranca casi vacía y crece con cada REQ. El de la raíz lo escribe el arquitecto con el agente, porque describe acuerdos del ecosistema que no están en ningún repo.

Un repo suelto, sin el kit, usa el prompt del apéndice A. Es el mismo contenido del contrato `/doc-contexto`, escrito para pegar.

---

## Verificación del taller

Abrir una sesión en la raíz del workspace y comprobar:

1. `/context`: el prefijo carga el `AGENTS.md` de la raíz y nada que no sea del proyecto.
2. Preguntar: «¿qué células hay, qué repos tiene cada una y cómo consulto los datos?». La respuesta debe salir del `AGENTS.md`, sin inventar.
3. Pedir una consulta de solo lectura real (por ejemplo, la definición de una tabla). Debe correr con el comando documentado.
4. Pedir que corra las pruebas de un repo con el comando de su `AGENTS.md`.
5. Pedir algo prohibido (una escritura en PROD). Debe negarse citando la regla.

Si los cinco pasan, el taller está montado y el primer `/iniciar` puede arrancar.

---

## Mantenimiento del kit

Los comandos, agentes y skills del método viven en `.claude/` y se versionan con el workspace.

- **Un comando global tapa al del proyecto.** Si existe un archivo con el mismo nombre en `~/.claude/commands/` (en Windows, `%USERPROFILE%\.claude\commands\`), Claude Code carga ese y no el del proyecto. Nunca crear un comando global con el nombre de uno del kit. Si un comando «no responde» a una edición, revisar primero los globales.
- **Las skills de mattpocock son forks.** `to-spec` y `to-tickets` están reescritas para el método; `code-review`, `domain-modeling` y las demás cambian los punteros al glosario y a la spec. `npx skills update` las pisa con la versión original. Para traer cambios de upstream: clonar el repo de skills aparte, `diff -ru` skill por skill y aplicar a mano.

---

## Apéndice A: prompt para crear `AGENTS.md` en un repo sin kit

```
Actúa como explorador: lees y documentas, no modificas código de producto.

Objetivo: escribir AGENTS.md en la raíz de este repositorio. Es la memoria
que un agente de IA cargará al inicio de cada sesión en este repo, así que
debe ser corto (máximo 80 líneas), concreto y verificado.

Reglas:
1. No documentes nada que no hayas verificado en el código, la configuración
   o la base de datos. Lo que infieras sin verificar, márcalo "POR CONFIRMAR".
2. Explora con subagentes si los tienes (stack, convenciones, pruebas, base de
   datos, integraciones, trampas); si no, cubre esos focos en serie.
3. Si existe un CLAUDE.md o AGENTS.md genérico (scaffolding, comandos que no
   aplican), reemplázalo; conserva solo lo que siga siendo cierto.
4. No repitas reglas del ecosistema que vivan en un AGENTS.md del nivel
   superior; aquí va solo lo de este repo.
5. Nada de consejos genéricos de buenas prácticas. Solo lo que es verdad aquí.

Secciones, en este orden:

## Qué es
Dos o tres frases: qué hace el sistema, quién lo consume, con qué habla.

## Convenciones
Rama principal y de dónde nacen las ramas de trabajo. Estructura de carpetas
real. Nombres (idioma, prefijos). Cómo se agrega una funcionalidad nueva sin
romper lo viejo. Patrones que el código ya sigue; no los que te gustaría.

## Base de datos y procedimientos almacenados
Motor y versión. Cómo se conecta el agente en modo solo lectura (comando
exacto; la credencial vive fuera del repo). Dónde está la lógica de negocio:
procedimientos centrales, cómo se nombran, dónde se lee su definición.
Tablas principales y sus claves. Qué no se ejecuta nunca contra producción.

## Pruebas y verificación
Comando exacto para correr las pruebas y para correr una sola. Si no hay
pruebas, dilo. Estado actual de la suite antes de tocar nada. Linter si existe.

## Trampas
Cosas que ya le costaron tiempo a alguien: paquetes que no instalan,
configuración que falta en el clon, comportamientos que parecen error y no lo
son, acoplamientos escondidos. Una línea por trampa, con el archivo o la tabla.

## Deploy
Cómo llega a producción y quién lo hace. Orden entre repos si aplica.

Cierra el archivo con la línea "> Actualizado: {fecha de hoy}".
Al terminar, lista en el chat lo que quedó POR CONFIRMAR y a quién preguntarle.
```

---

## Apéndice B: la llave con SQL Server y procedimientos almacenados

**Usuario para el agente** (lo crea el DBA). Solo lectura de datos y de definiciones; sin ejecutar nada:

```sql
CREATE LOGIN agente_ia WITH PASSWORD = '{…}';
USE {bd};
CREATE USER agente_ia FOR LOGIN agente_ia;
ALTER ROLE db_datareader ADD MEMBER agente_ia;
GRANT VIEW DEFINITION TO agente_ia;   -- para leer el código de los SP y las vistas
-- Sin EXECUTE: un SP puede escribir aunque su nombre parezca de consulta.
```

**Credencial fuera del repo.** En el home del usuario, por ejemplo `~/.sqlcmd-agente.env` con las variables `SQLCMDSERVER`, `SQLCMDUSER` y `SQLCMDPASSWORD`; el comando documentado en `AGENTS.md` las carga antes de llamar a `sqlcmd`. La contraseña nunca va en un comando ni en un documento.

**Cómo lee el agente un procedimiento:**

```sql
SELECT OBJECT_DEFINITION(OBJECT_ID('dbo.sp_SaldoCliente'));
-- o, para listarlos:
SELECT o.name, m.definition FROM sys.sql_modules m JOIN sys.objects o ON o.object_id = m.object_id WHERE o.type = 'P';
```

**Procedimientos versionados.** Exportarlos a `docs/contexto/sps/{esquema}.{nombre}.sql` con un script que corra `sys.sql_modules` y escriba un archivo por procedimiento. Así el agente los lee sin conectarse, hay historial en git, y la base viva se usa solo para verificar. Repetir la exportación cuando cambien.

**Consultas acotadas.** Todo `SELECT` que haga el agente lleva `TOP` o filtro: la salida vuelve a viajar en cada petición de la sesión.
