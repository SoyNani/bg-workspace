# Convenciones compartidas de los flujos

Leer esto antes de ejecutar cualquier fase. Aplica igual en Claude Code, Codex o cualquier harness.

---

## Cómo se invoca

`/iniciar APP-170 <idea>` y «usa el flujo /iniciar para APP-170» son la misma fase. El modelo **lee el contrato** `docs/metodologia/flujos/{fase}.md` y lo ejecuta. Las skills de un vendor son adaptadores, no la fuente de verdad.

Al arrancar, una línea: `Fase: {nombre} · Harness: {…} · Modelo: {…}`.

---

## Desempate entre hojas

Si un contrato de fase y estas convenciones dicen cosas distintas, **las convenciones mandan en el cierre y en el presupuesto de contexto**; **el contrato de la fase manda en lo que esa fase produce**. Una orden del arquitecto en el chat manda sobre las dos, salvo: producción solo lectura, sin `--force`, sin `reset --hard`, sin merge a la rama destino y sin ejecutar DDL en la base viva. El agente sí escribe `migracion.sql`; no lo ejecuta en producción.

---

## Una fase por sesión

Cada fase termina escribiendo `{REQ_PATH}/corte.md` (plantilla `docs/templates/corte.md`: fase cerrada, qué quedó aprobado, siguiente paso, qué no reabrir), commit de `docs/` en silencio (antes, `git pull --rebase` del workspace: otra persona pudo cerrar otro repo del mismo REQ), y la última línea del reporte con el siguiente comando: «Siguiente: `/{fase} {ID}` en sesión nueva».

**El agente no arranca la fase siguiente por iniciativa propia.** Abrir sesión nueva es la recomendación, no una orden. Única excepción: `/implementar` con todas las tasks `[x]` encadena `/auditoria`, `/post-auditoria` y `/re-auditoria` (hasta 2 rondas) en subagentes con contexto limpio, y para antes de `/qa` (contrato `implementar.md` §Después de implementar). Motivo medido: el 88 % del costo de la metodología era contexto acumulado releído en sesiones que encadenaban fases.

Si el arquitecto pide la fase siguiente en esta misma sesión, se ejecuta. Antes queda escrito el corte de la fase que termina, y el reporte lleva la línea «sigo en esta sesión porque lo pediste».

**Presupuesto por fase**, no un porcentaje de la ventana: **300 mil** para el orquestador de `/implementar` (el código y las revisiones viven en subagentes; en su contexto quedan reportes cortos), **150 mil** para el resto. El agente no ve la barra de contexto y no inventa la cifra. Las señales no cierran nada: **avisan y preguntan**. Cuando la entrevista de `/iniciar` o `/roadmap` pasa de cuatro rondas, cuando `/iniciar` entra en salida de partición, o cuando el arquitecto dice que el contexto va alto, el agente escribe el corte con lo decidido hasta ahí y pregunta si sigue en esta sesión o en una nueva. Sigue solo con respuesta explícita. Una entrevista arquitectónica no se da por terminada hasta vaciar la frontera; si eso toma dos sesiones, el corte lleva las incógnitas abiertas y la nueva arranca en la primera. Un «sí» a una pregunta de partición no es «sigue aquí»: primero el cierre y el aviso.

`/retomar` no es una fase y no escribe `corte.md`. Si la orden nombra la fase siguiente («retoma APP-170 y sigue con implementar»), esa fase arranca en esta sesión con la línea de arriba.

Dentro de `/iniciar`, el mockup es un paso de la spec, no la fase siguiente: no escribe corte propio.

**El orquestador no lee, delega.** Exploración de código, diff de una rama base, antecedentes, mapas de contexto largos: un subagente lee y devuelve la conclusión en ≤ 10 líneas. El orquestador nunca abre la spec de otro REQ, `lessons.md` ni un archivo de más de 300 líneas por sí mismo.

---

## Células y repos

Una **célula** agrupa los repositorios de un producto o app: puede tener uno solo o varios (por ejemplo, su back y su front). Cada repositorio vive en `repos/{celula}/{nombre}/` y es de tipo **front** o **back**. `AGENTS.md` §Células es el inventario.

`{repo}` siempre es la ruta `{celula}/{nombre}` (`tienda/api`), también si la célula tiene un solo repo: así `repos/{repo}` y `worktrees/{ID}/{repo}` valen en todos los casos. `{principal}` es la rama principal de ese repo. Un repo que no está en §Células no se toca: primero se agrega. Un REQ puede tocar repos de varias células; la rama siempre es `feature/{ID}` en cada repo.

**`repos/` y `worktrees/` están en `.gitignore`:** desde la raíz, Glob y Grep no los ven y devuelven vacío aunque existan. Para buscar, pasar como `path` la carpeta de la célula o del repo. Para saber si existe, `ls repos`. Un resultado vacío desde la raíz no prueba nada.

El tipo del repo decide qué se exige:

| | Front | Back |
|---|---|---|
| Mockup | Obligatorio si hay pantalla (`mockup.md`) | No aplica |
| Contrato entre repos | Consume el de la task que la bloquea | Lo declara en el plan: método, ruta, payload y respuesta de ejemplo |
| Auditoría | R6 si hay mockup; R7 si hay entrada de usuario | R5 si hay SQL; R4 y R7 según el diff |
| Ficha | `[F]` | `[B]` |

---

## Resolver `{REQ_PATH}`

Del identificador (`APP-170`, `WEB-002`, `APP-156-1`):

1. Prefijo = lo anterior al primer guion.
2. Si existe `docs/proyectos/{prefijo}-*/roadmap.md` y el ID está en él → `{REQ_PATH}` = `docs/proyectos/{match}/requirements/{ID}/`, y el bloque del ID en el roadmap es la entrada del REQ (alcance, linaje, repos, incógnitas).
3. Si no → `{REQ_PATH}` = `docs/requirements/{ID}/`.

---

## Idioma y documentos

- Interacción y documentos en español con tildes; código sin tildes.
- Títulos «Dónde: qué se ajusta y para qué», en una línea y con palabras simples, para que alguien sin contexto entienda el problema y la solución: sin lista de pantallas entre paréntesis, redactado en términos simples. Ejemplo: «Facturación: ajustar para que el descuento por volumen se refleje en el total de la factura». No adornes una idea sencilla con metáforas o frases rebuscadas solo para sonar más elegante. Si alguien del negocio no lo entiende de una leída, está mal. Tono de especificación en `spec.md`: afirmativo, presente, sin «se debería» ni «garantizar».
- Un hecho en un solo documento. La spec **referencia** al brainstorming, no lo reescribe; el plan referencia a la spec.
- Conclusión directa: cerrar con la acción en una frase, con su condición si la tiene («si X, haz Y»). Sin repasar contexto ni alternativas; los detalles, solo si los piden. Un mensaje para el equipo: pocas líneas, acciones y hora.

---

## Datos

El acceso y el comando exacto están en `AGENTS.md` §Datos. PROD es solo lectura. Antes de afirmar una tabla, columna o colección, leer su definición real. Acceso caído: primera línea «Acceso a datos caído: actívalo para {…}», parar la task, no inventar, dejar el punto de reanudación en `corte.md`.

---

## Motor de entrevista y síntesis

El motor son las skills de Matt Pocock instaladas en `.claude/skills/` de este workspace, **usadas dentro del contrato**, nunca en su lugar:

| Contrato | Skill del motor | Qué hace dentro del contrato |
|---|---|---|
| `/iniciar`, `/roadmap` | `grilling` | Rondas de preguntas: toda la frontera de una vez, cada una con recomendación. Los hechos los busca un subagente, nunca se le preguntan al arquitecto |
| `/iniciar`, `/roadmap` | `domain-modeling` | Señala términos que chocan con el `GLOSSARY.md`; escribe glosario y ADRs cuando cristalizan |
| `/iniciar` | `to-spec` (adaptada) | Sintetiza `brainstorming.md` + conversación en `spec.md`, sin preguntar |
| `/planear` | `to-tickets` (adaptada) | Tasks verticales, cada una demostrable sola y con «bloqueada por» |
| `/implementar` | `tdd` | Rojo, verde, refactor en las costuras acordadas en el plan (lo carga el `ejecutor`) |
| `/implementar` (cierre de task), `/auditoria` | `code-review` | Dos ejes en subagentes paralelos: estándares del repo y fidelidad a la spec |
| `/fix` | `diagnosing-bugs` | Reproducir, minimizar, hipótesis, instrumentar, corregir |

**Modelo y esfuerzo por rol.** Los agentes del método viven en `.claude/agents/` con `model` y `effort` en el frontmatter:

| Trabajo | Agente | Modelo | Esfuerzo |
|---|---|---|---|
| Comando puntual con salida corta (`grep`, `git log`, la definición de una tabla) | ninguno: directo | — | — |
| Ubicar archivos o usos en muchos lugares | `buscador` | haiku | low |
| Leer y resumir código, diffs o mapas largos | general con `model: sonnet` | sonnet | — |
| Escribir una task | `ejecutor` | según la línea **Ejecutor** del plan: sonnet en UI, CRUD y mecánico; opus en permisos, dinero, concurrencia o reglas de dominio con casos borde | high |
| Revisar una task | `revisor-estandares`, `revisor-spec` | sonnet | high |
| Auditar | `auditor` | opus | high |
| Orquestar, decidir, entrevistar, sintetizar spec | la sesión | opus | medium; high en P0, spec y entrevistas |

Fable 5.1 cuesta 2,5 veces Opus en entrada y salida y es más lento: va donde Opus con esfuerzo alto se queda corto, nunca como orquestador ni como auditor por defecto. Una auditoría adicional con otro modelo u otro harness (Fable, Codex) la lanza el arquitecto cuando quiere; no es parte de la cadena. Lanzar un subagente tiene costo fijo: para una búsqueda de una línea, directo.

**Carga.** Citar una skill en prosa no la carga: el comando adaptador debe decir «llama la herramienta Skill con `x`», una llamada por skill (convención de mattpocock/skills 1.3). Medido el 2026-10-05: en 25 sesiones, `tdd`, `code-review` y `to-tickets` nunca se cargaron.

**Precedencia.** Si la skill difiere del contrato en ceremonia (dónde se guarda, cuándo se pasa de fase, qué gate hay, publicar a un tracker), manda el contrato. Su técnica se usa siempre.

**Preguntas en Claude Code:** por `AskUserQuestion`, en lotes de 2 a 4 con opciones cerradas y la recomendación como primera opción marcada «(Recomendada)». Antes de la pregunta, si es decisión técnica: un párrafo simple y un caso real con cifras. Una regla de cálculo o un hallazgo se explica con una tabla de 2 a 4 filas con cifras (fechas, montos), en términos de lo que se ve en pantalla y sin jerga del código; luego una línea con la propuesta. Ante un caso borde, proponer la regla más simple antes que distinguir casos. De a una solo cuando la respuesta condiciona la siguiente. **No preguntar lo que una regla existente ya resuelve** ni lo que un subagente puede averiguar.

**Tamaño de la ceremonia.** Al arrancar `/iniciar`, clasificar y decirlo: *acotado* (cambio sobre un flujo que ya existe en el repo, ≤ 3 resultados nuevos) → entrevista corta, spec corta; *arquitectónico* (capacidad nueva, otro módulo, cambia interfaces de otros) → entrevista completa. Ante la duda, el más pesado. La complejidad descubierta a mitad sube el camino, nunca baja.

---

## Contexto de dominio

Antes de entrevistar o implementar, leer si existe (por subagente si pasa de 300 líneas):

- `docs/contexto/GLOSSARY.md` → glosario y ADRs del ecosistema.
- `docs/proyectos/{PREFIJO}-*/GLOSSARY.md` → glosario y ADRs del proyecto.
- `docs/contexto/{MÓDULO}.md` → mapa del módulo. Si no existe y el módulo es opaco: `/doc-contexto` primero.
- `repos/{repo}/AGENTS.md` → convenciones y trampas del repo.

No existe `lessons.md`: las lecciones viven en esos cuatro destinos (`AGENTS.md` §Aprendizaje).

---

## Linaje y tren

Todo REQ declara de dónde nace, en la **primera ronda** de `/iniciar`, y queda en la spec §Despliegue y en el roadmap si lo hay:

- **Nace de `{principal}`**: no depende de nada sin desplegar.
- **Nace de `{ID-BASE}`**: depende de un REQ aprobado pero sin desplegar. La rama `feature/{ID}` sale de `feature/{ID-BASE}`; la entrevista y la spec se hacen contra ese código, no contra {principal}. Un subagente trae el diff `{principal}...feature/{ID-BASE}` de los archivos que este REQ tocará, como «lo que ya cambió y se da por hecho».

Una cadena de REQ que nacen unos de otros es un **tren**. El roadmap del proyecto es el tren: la columna «Nace de» es el linaje y la tabla de estado dice cuál es la punta. Reglas del tren:

- Antes de auditar un REQ del tren, `git pull` de su base: si la base recibió correcciones, este REQ las hereda antes del veredicto.
- Un solo PR y un solo deploy por tren, cuando la punta pasa `/qa`. No se mergea uno a uno a `{principal}` si comparten DDL o módulo.
- Si dos REQ vivos tocan el mismo archivo y ninguno nace del otro, se declara en la spec de ambos y se decide quién va primero antes de implementar.

---

## REQ hijo

Un cambio sobre algo **ya entregado** que agrega, modifica o elimina un resultado esperado no es REQ nuevo ni `/fix`: es hijo. ID `{ID-PADRE}-{n}`, carpeta hermana, subtarea del padre en el tracker, spec corta (`docs/templates/spec-hijo.md`), fila en la spec del padre §Cambios posteriores al aprobarse. Rama base `{principal}` si el padre está en producción, `feature/{ID-PADRE}` si no. Ciclo proporcional: auditoría R1 + R2 sobre el diff (+ R5 si hay SQL).

**No es hijo:** capacidad nueva, otro módulo o más de tres resultados nuevos → REQ nuevo con linaje declarado. Color, texto o ≤ 3 archivos sin lógica → `/fix`.

---

## Estado del REQ

Se infiere de `{REQ_PATH}/`. `corte.md` es el cursor y manda sobre la inferencia.

| Artefactos | Fase | Siguiente |
|---|---|---|
| Solo `brainstorming.md` | Diseño | Continuar `/iniciar` desde la primera incógnita abierta |
| + `spec.md` | Spec lista | `/planear` (la invocación aprueba la spec) |
| + `plan.md` sin `[x]` | Listo para implementar | `/implementar` |
| `plan.md` mixto | Implementación | Seguir desde la primera `[ ]` |
| Todas `[x]`, sin `auditoria.md` | Implementado | `/auditoria` |
| `auditoria.md` CHANGES_REQUESTED | Post-auditoría | `/post-auditoria` |
| `auditoria.md` APPROVED | Cierre | `/qa` → PR del tren → deploy |

---

## Aprobación

El arquitecto es el gate. Aprueba diciéndolo («dale», «aprobado») o invocando la fase siguiente: `/planear` aprueba la spec, `/implementar` el plan, `/iniciar {PREFIJO}-001` el roadmap. No pedir ratificación de lo que la invocación ya aprueba. Lo que sí frena: que el artefacto previo no exista, o una objeción escrita en el propio artefacto.

**Reabrir una decisión ya tomada.** Si a mitad de fase el arquitecto duda de una pieza aprobada («¿y si lo quitamos?»), no ceder ni insistir: tres razones con evidencia del código, una tabla camino → tasks → qué se pierde, y la opción reducida como primera opción de la pregunta. Mostrar qué tasks ya aprobadas no dependen de la pieza en duda. Suele objetar el costo, no la idea.

---

## Proyecto padre

Si `{REQ_PATH}` cuelga de `docs/proyectos/{X}/`, cada fase al cerrar actualiza **solo la fila del REQ** en la tabla de estado de `roadmap.md`: fase y fecha. Nada más se toca del proyecto.
