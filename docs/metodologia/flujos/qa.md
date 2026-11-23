# Flujo `/qa` — el documento para el developer que toma el REQ

Rol: **documentador**. No modifica código de producto.

Leer antes: [`_convenciones.md`](_convenciones.md). Plantilla de salida: `docs/templates/qa.md`.

## Audiencia

El **developer** que valida y da el visto bueno antes de desplegar. Es el archivo que el arquitecto comparte (tracker, chat, PR).

No es un script para tester sin contexto técnico. Nombrar columna, rama, BD y query es el punto.

Si piden “brief para el dev” o “brief de validación”: **este** flujo genera `{REQ_PATH}/qa.md`.

Un solo archivo aunque el REQ toque varios repos. SQL y orden de deploy van **una vez** (secciones 3 y 4). En §2, §2b, §6 y §9, un subbloque por repo para no mezclar comandos ni casos.

## Precondición

Ideal: `{REQ_PATH}/auditoria.md` con `APPROVED` (HEAD y OPS son reales).

Si aún no hay APPROVED: la invocación de `/qa` cuenta como pedido. Generar igual, sin preguntar, con banner al tope:

> Borrador: la auditoría no está APPROVED. Ramas, HEAD y “SQL ya aplicado” pueden estar sucios. Regenerar después del veredicto.

## Qué leer (en este orden)

1. `{REQ_PATH}/spec.md` — sobre todo §2, §4 Excluido, §7 Despliegue, §10 Cambios posteriores, OPS
2. `{REQ_PATH}/plan.md` — HEAD, worktrees, OPS, as-built
3. `{REQ_PATH}/auditoria.md` — veredicto, residuales, gates de deploy
4. `migracion.sql` / `saneo.sql` si existen
5. Mockup si hay UI
6. Git real de cada worktree/rama `feature/{ID}` (no confiar en la spec para base/HEAD)
7. BD real con el acceso de `AGENTS.md` §Datos (`_convenciones.md` §Datos): verificar si el SQL ya está en PROD y que los SELECT de visto bueno corren

## Qué NO va

- Lista de archivos tocados (eso es `git diff --stat`)
- Decisiones técnicas largas (eso es spec/auditoría)
- Un escenario por cada criterio de aceptación
- Checklist ceremonial (“Parte 1 revisada”, “aprobado para producción”)
- Segunda spec. Segunda auditoría.

## Estructura obligatoria del `{REQ_PATH}/qa.md`

Seguir `docs/templates/qa.md`. Las secciones, en ese orden. Si una no aplica, no se borra: se escribe la línea explícita (“Este REQ no toca esquema ni datos”).

Extensión: **la que exijan los escenarios**. Un REQ con cuatro casos y sin SQL cabe en 80 líneas;
uno que cruza tres repos, siembra permisos y tiene siete escenarios necesita más, y recortarlo lo
empeora. La cobertura manda sobre el largo.

Tope duro: **250 líneas**. Pasado ahí, lo que sobra no suele ser cobertura sino relleno de lo que
la sección «Qué NO va» ya prohíbe: decisiones técnicas largas, listas de archivos tocados, un
escenario por criterio de aceptación, checklist ceremonial. Los bloques de SQL y de comandos
copiables que exigen §2 y §5 no cuentan como relleno.

### 1. Qué es (máximo 5 líneas)

Qué se implementa, en qué módulo, para qué. Qué NO toca. Tono formal, nombres reales.

### 2. Qué levantar

Tabla repo / rama / base / HEAD (verificados en git). Comandos copy-paste para checkout, dependencias y **tests del delta**. Variables de entorno nuevas, permisos, mockup. Si no hay: “ninguna”.

### 2b. Qué se hizo (por repo, 5–8 viñetas)

Endpoints, pantallas, tablas, jobs y archivos clave que el dev va a encontrar en la rama. Fuente: `plan.md` as-built. Cero narrativa: nombre real + una frase.

### 3. SQL — ejecutar o no

- Si no hay SQL: **una línea**. “Este REQ no toca esquema ni datos. No ejecutar nada.”
- Si hay:
  - orden respecto al binario (columnas **antes** del cron/web; saneo **después** si aplica)
  - archivo, base (según `AGENTS.md` §Datos)
  - SELECT de verificación con resultado esperado (“existen las 5 columnas”, “el índice está”)
  - Prohibido desplegar el binario que escribe esas columnas si el SELECT no cuadra

El SQL completo vive en `migracion.sql`; aquí va la instrucción operativa, no el dump.

### 4. Orden de deploy

Tabla numerada, inmutable. Rollback en una línea.

### 5. Visto bueno (queries)

SELECTs copy-paste, IDs reales cuando aporten, forma esperada. Fuente: spec §{sección de validaciones}, verificaciones de `migracion.sql`, residuales de auditoría. **Ejecutarlos al generar el QA** (acceso de `AGENTS.md` §Datos) y dejar constancia de la fecha.

“Si esto no da, no hay merge.”

REQ solo UI: 1–2 checks observables (contraste, copy, permiso). Sin inventar SQL.

### 6. Casos mínimos (4–8, no más)

- El happy path del problema que originó el REQ
- La regresión que no debe volver
- Un error / 422
- Un gotcha de interfaz si aplica

Pasos cortos + resultado observable. Cómo acceder (URL, menú, permiso) va aquí una vez, no en una Parte 2 aparte.

### 7. Gotchas

Solo lo que parece bug y no lo es, o quema la tarde: rama base, SQL ya aplicado o no, no tocar datos de clientes reales, chips que mienten por diseño, etc.

### 8. No reabrir

Excluido del REQ. “Si ves X, no es de este ticket.”

### 9. Para tomar el módulo

- **Leer en orden (máximo 5):** archivo → qué es. Solo los que explican el delta.
- **No tocar:** archivos o mecanismos que este REQ deja intencionalmente como están, con el motivo.
- **Qué falta para cerrar:** PR por repo, OPS pendientes, deploy, siguiente REQ que depende de este.

## Calidad

El developer, en menos de 3 minutos, debe poder:

1. saber qué rama sacar
2. saber si tiene que correr SQL y en qué BD
3. saber qué query demuestra que puede desplegar
4. saber qué probar primero en pantalla

Si no, el documento es demasiado largo o demasiado abstracto.

Ramas y “SQL ya aplicado” se verifican en git y BD **en el momento**. Si el acceso a datos está caído, decirlo; no copiar un SELECT viejo como hecho.

## Tracker

`/qa` no escribe en el tracker. Si el REQ tiene tarjeta, el arquitecto comparte ahí este `qa.md`. Si `qa.md` cambia, la tarjeta se actualiza.

## Cierre documental (solo si la auditoría está APPROVED)

En la misma pasada, sin pedir permiso aparte:

1. Completar en `spec.md` el encabezado `Estado:` («implementada · auditoría APPROVED {fecha}») y §9 Estado (commits, ramas, fecha, veredicto).
2. Si hubo correcciones del arquitecto en el REQ y no hay lección registrada, escribirla en `repos/{repo}/AGENTS.md` sección Trampas o en `docs/contexto/` del módulo (por subagente si el archivo es largo).

Lo que NO hace este flujo: merge, PR ni deploy. Eso lo pide el arquitecto explícitamente. Dejar en el resumen la lista exacta de lo que falta para cerrar (PR por repo, SQL OPS, deploy).

## Cierre

1. Escribir `{REQ_PATH}/corte.md` con la plantilla `docs/templates/corte.md`: veredicto usado, qué quedó en `qa.md`, qué falta para desplegar.
2. Si `{REQ_PATH}` cuelga de un proyecto: actualizar solo la fila del REQ en `roadmap.md` (fase «done» y fecha, si la auditoría está APPROVED).
3. Commit de `docs/` en silencio.
4. Última línea: «Siguiente: PR y deploy, fuera del método».

## Salida

- `{REQ_PATH}/qa.md`
- Resumen al arquitecto: SQL sí/no, casos mínimos, queries de visto bueno, si OPS-1 ya está en PROD, qué falta para cerrar
