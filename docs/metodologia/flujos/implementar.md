# Flujo `/implementar` — plan aprobado → código verificado

Rol: **orquestador**: subagentes `ejecutor` escriben el código y la sesión verifica, commitea y marca (`--directo`: la sesión escribe). El plan es el contrato.

Leer antes: [`_convenciones.md`](_convenciones.md).

## Precondición

`{REQ_PATH}/plan.md` aprobado (invocar `/implementar` lo aprueba). Si no existe: indicar `/planear`.

## Restricciones

- Nada fuera del plan. Si el plan no fija un detalle: resolverlo con la spec, el mockup, `AGENTS.md` del repo y `docs/contexto/`; anotar la decisión en la task. Preguntar solo si dos lecturas del plan dan código materialmente distinto.
- No marcar `[x]` una task de SQL sin BD real. No marcar `[x]` sin la verificación de la task ejecutada en esta sesión.
- **Recorrido seguido (por defecto).** La sesión recorre todas las tasks en orden de bloqueos hasta terminar o hasta que ninguna pueda avanzar. `--una` vuelve al modo anterior: un bloque de tasks y corte.
- **`--repo {repo}`: solo las tasks de ese repo.** Para planes con **Reparto: por repo**, donde cada repo lo lleva una persona en su propia sesión (por ejemplo, el back y el front de una célula). La sesión toma solo las tasks cuya línea **Repo** es ese repo, crea solo ese worktree y pushea solo esa rama; las demás tasks no las lee ni las marca. Una task suya bloqueada por una task de otro repo: si esa task está `[x]` en `plan.md` y su rama pusheada, `git fetch` y se construye sobre ella; si no, se construye sobre el **Contrato** del plan con datos simulados y la evidencia dice «sobre el contrato de T{n}, sin integrar». Sin `--repo`, la sesión recorre los repos que haga falta, como siempre.

## Pasos

1. **Base y worktree.** La base la dice el plan (linaje de spec §7, o el roadmap). No se pregunta: se anuncia por repo «`{repo}`: `feature/{ID}` desde `feature/{ID-BASE}`, HEAD {hash}». Solo si `git fetch` muestra que la base declarada ya está en `{principal}` o que otra rama viva toca los mismos **Files**, se dice en una línea y se pide el sí. Worktree en `worktrees/{ID}/{repo}`, creado desde `repos/{repo}`. Dependencias y variables de entorno según el `AGENTS.md` del repo. El `.env` del worktree se copia desde el clon en `repos/{repo}`, después de `git worktree add` y en un comando aparte; si una regla de permisos bloquea el `cp`, lo corre la persona con `!`. Nunca levantar la app ni correr la suite contra PROD: sesión, caché, cola y migraciones escribirían ahí. Antes de la suite, confirmar que el `.env` del worktree no apunta a PROD.
2. **Tren.** Si nace de otro REQ: `git pull` de la base antes del primer commit y antes de cerrar la sesión. Si la base cambió, se reporta qué entró.
3. **Contexto.** `corte.md`, plan, spec (y la del padre si es hijo), mockup, `AGENTS.md` de cada repo. Nada más.
4. **Task por task**, respetando «Bloqueada por» (ver «Recorrido seguido»):
   - Cada task la escribe un subagente `ejecutor` (`.claude/agents/ejecutor.md`) con el modelo de su línea **Ejecutor** del plan; `--ejecutor {modelo}` la sobrescribe para todo el REQ. Plan sin esa línea: sonnet, salvo permisos, dinero, concurrencia o regla de dominio con casos borde, que van con opus. `--directo`: la sesión escribe ella misma. Anunciar el modo.
   - **`tdd`** en la costura de prueba que fijó el plan: rojo, verde, refactor. Si el repo no tiene harness de tests, decirlo y verificar por el criterio del plan.
   - Done de la task: compila y lint; SQL verificado en BD; verificación del plan ejecutada; copy con tildes. UI: captura de la pantalla real junto al mockup a los anchos objetivo de la célula (1440 y 390 px si su ficha no dice otros), o al ancho del modal, con la lista de diferencias. Sin sesión para levantarla: pendiente explícito para R6.
   - **`code-review` de la task** en dos ejes por subagentes `revisor-estandares` y `revisor-spec`, lanzados por la sesión. La sesión juzga cada hallazgo (comprueba el dato, baja de severidad lo que ya es costumbre del módulo, descarta lo falso) y devuelve al mismo `ejecutor` por mensaje solo los P0/P1 aceptados; un borde de lógica se corrige con un test que primero falle. El resto queda anotado en la task.
   - Marcar `[x]` con la evidencia en una línea. Commit por task en `feature/{ID}`. El commit es parte del done.
5. **Cierre de sesión.** Suite completa del repo una vez. Diff contra el alcance del plan: cero scope creep. `git push origin feature/{ID}` por repo, sin force, sin merge a la rama destino. Fila del roadmap si lo hay. `corte.md` siempre, aunque todo esté `[x]`: fase, tasks hechas, HEAD por repo, pendiente inmediato («`/auditoria`» o «T5 desde el paso 2»), no reabrir. Con **Reparto: por repo**, `corte.md` lleva un bloque por repo y cada sesión escribe solo el suyo; antes del commit de `docs/`, `git pull --rebase` del workspace, porque otra persona pudo cerrar su repo en paralelo. «Siguiente: `/implementar {ID}` T{n}» o «`/auditoria {ID}`», en sesión nueva. Si todas las tasks quedaron `[x]`, después del push sigue la cadena de «Después de implementar».

## Recorrido seguido

Antes de la primera task y al cerrar cada una, la sesión intenta las verificaciones pendientes (acceso a datos, R6 en el navegador con base local o de prueba). Después elige la siguiente task según el estado de lo que la bloquea:

| Estado de la task que bloquea | Qué hace con la que espera |
|---|---|
| `[x]` hecha y verificada | La arranca normal |
| Código commiteado, falta una verificación externa (acceso a datos, R6) | La arranca sobre ese código y anota en su evidencia «sobre T{n} sin verificar»; si esa verificación obliga a cambiar código, se revisa la dependiente |
| Sin código, frenada por un bloqueo real | La salta con todo lo que cuelga de ella y sigue con las independientes |
| Sin código y ninguna otra task puede avanzar | Para: `corte.md` con lo que la destraba |

Nunca se construye sobre código que no existe. Las verificaciones pendientes se acumulan en una lista del `corte.md`, no cortan la sesión. Una pregunta al arquitecto solo cuando dos lecturas del plan dan código materialmente distinto.

## Después de implementar

Con todas las tasks `[x]`, la sesión no espera al arquitecto para verificar:

1. Lanza `/auditoria {ID}` en un subagente `auditor` (Opus, contexto limpio, sin la conversación de la implementación) y commitea su `auditoria.md`. Un solo auditor: si el arquitecto quiere otra mirada (Fable, Codex u otro harness), la lanza él aparte y deja `auditoria-{modelo}.md`; `/post-auditoria` toma la unión de los hallazgos de todos los `auditoria*.md` del REQ.
2. Si sale CHANGES_REQUESTED: `/post-auditoria` (la sesión, con `ejecutor` para el código) y `/re-auditoria` en un `auditor` nuevo. Máximo 2 rondas; si sigue en CHANGES_REQUESTED, para.
3. Para siempre antes de `/qa`, PR y deploy: publican hacia afuera y los decide el arquitecto.
4. Avisa al arquitecto con una notificación: veredicto, hallazgos abiertos y verificaciones que esperan de él.

Si quedan tasks sin `[x]` por verificaciones del arquitecto, no audita: avisa qué falta. `--una` no encadena. Con `--repo`, «todas las tasks» son las de **todos** los repos del plan: si otro repo tiene tasks `[ ]`, la sesión cierra con «faltan tasks de `{repo}`; la auditoría la lanza quien cierre ese repo», y la audita quien cierra la última. La auditoría es del REQ completo, con los worktrees de todos los repos, porque es el primer punto donde las ramas se ven juntas.

## Orquestador y ejecutores

La sesión orquesta; los subagentes `ejecutor` escriben. Cada uno recibe un prompt autocontenido: task literal, contratos, rutas del worktree, datos ya verificados, casos borde conocidos. No hereda el chat; sus reglas fijas viven en `.claude/agents/ejecutor.md`. Secuencial: la task N se despacha tras verificar N-1; nunca dos subagentes escribiendo en el mismo worktree a la vez. La sesión no confía en el reporte: revisa el diff, re-ejecuta la verificación y, en un borde de lógica, comprueba que el test nuevo falle con el código anterior. Solo la sesión corre SQL, maneja credenciales, commitea, pushea y marca `[x]`; corre la suite ella misma. La lectura amplia (ubicar usos, diffs de otras ramas) va a `buscador` o a un subagente Sonnet, no al contexto de la sesión. Si un subagente muere: `git status` y relanzar con el mismo prompt.

## Salida

- Código en `feature/{ID}` pusheado, `plan.md` con `[x]` y evidencia, `corte.md`.
