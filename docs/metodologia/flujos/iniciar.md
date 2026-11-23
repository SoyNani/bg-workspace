# Flujo `/iniciar` — idea → spec aprobada

Rol: **orquestador**. No escribe código. No lanza `/planear`.

Leer antes: [`_convenciones.md`](_convenciones.md). Plantillas: `docs/templates/brainstorming.md`, `docs/templates/spec.md` (o `spec-hijo.md`).

## Entradas

`/iniciar {ID} {idea}`, `/iniciar {ID} docs/ideas/{slug}.md`, o `/iniciar {ID}` con `brainstorming.md` ya existente (se retoma desde la primera incógnita abierta, nunca se vuelve a preguntar lo decidido). Si falta el ID: preguntar. Si el ID está en un roadmap, su bloque es la entrada: alcance de una línea, linaje, repos, incógnitas anotadas.

## Restricciones

- Presupuesto de sesión 150k. El único archivo vivo durante la entrevista es `brainstorming.md`.
- El orquestador no lee specs de otros REQ ni código: delega.
- La spec se sintetiza al final, en una pasada, sin volver a preguntar.
- Si hay UI, el mockup aprobado va **antes** de la spec (`mockup.md`).

## Pasos

1. **Arranque.** Crear `{REQ_PATH}/brainstorming.md` con la idea verbatim. Leer el bloque del roadmap si existe, y `GLOSSARY.md` del ecosistema y del proyecto (por subagente si son largos).
2. **Primera ronda, siempre las mismas tres cosas**, en una sola `AskUserQuestion` si no vienen ya del roadmap:
   - **Linaje:** ¿nace de `{principal}` o de un REQ sin desplegar? Antes de proponer una base, el subagente hace `git fetch` y comprueba con `merge-base --is-ancestor` qué ramas `feature/*` ya están en `origin/{principal}`: el `{principal}` local suele ir atrás y un REQ «vivo» en el índice puede estar desplegado. Si nace de `{ID-BASE}`, un subagente trae el diff `{principal}...feature/{ID-BASE}` de la zona que este REQ tocará y lo resume en «Terreno verificado» como lo que se da por hecho.
   - **Tamaño:** acotado o arquitectónico, con la propuesta del modelo y el motivo. Decirlo en voz alta; el arquitecto corrige.
   - **Hijo o nuevo:** si modifica un resultado ya entregado, es hijo (`_convenciones.md` §REQ hijo) y la spec es corta.
3. **Terreno.** Subagente: código real de la zona, definición real de las tablas nombradas, cifras de PROD si la idea las necesita. Diez líneas en `brainstorming.md` §2. Nada se afirma sin esta evidencia. Antes de afirmar que un repo no referencia una tabla o vista, `git pull --ff-only` de ese repo: el código que la usa puede estar en `origin/{principal}` sin bajar. Si el arquitecto duda de una fuente de datos, se valida cruzando fila a fila contra lo ya cargado en dos días concretos, no con totales.
4. **Entrevista con `grilling`.** Rondas: toda la frontera de una vez, cada pregunta con recomendación y, si es técnica, un párrafo y un caso con cifras antes. Al cerrar cada ronda: filas D# en §4, incógnitas en §3. `domain-modeling` activo: si un término choca con el `GLOSSARY.md`, señalarlo; si nace un término o una decisión que condiciona a otros REQ, escribirlo ahí. Acotado: una o dos rondas. Arquitectónico: hasta que la frontera esté vacía.
   - **Salida de partición.** Si a la segunda ronda se ve que son dos o más REQ independientes: parar y proponer la partición en una `AskUserQuestion` (aprobar, es uno solo, reordenar). Si se aprueba: se escribe `corte.md` con el brainstorming como insumo y la lista de REQ propuestos con su orden y linaje, y la última línea dice «Siguiente: `/roadmap {PREFIJO}` en sesión nueva». El roadmap no se arma aquí. Si tras ese cierre el arquitecto pide seguir, vale `_convenciones.md` §Una fase por sesión.
5. **Mockup** si hay UI: `/mockup` es un paso de esta fase. Se aprueba antes de redactar la spec y no escribe su propio `corte.md`.
6. **Spec con `to-spec` adaptada.** Sin preguntar: sintetiza §1 a §4 del brainstorming más la conversación en `spec.md` con la plantilla. Las decisiones se copian con su número; la justificación se referencia. Sin rutas ni código. Hijo: `spec-hijo.md` y fila en el padre §Cambios posteriores.
7. **Self-review** en una pasada: placeholders, contradicciones con D#, alcance que creció, tono, título «Dónde: qué». Corregir inline.
8. **Aprobación del arquitecto.** Presentar la spec en cinco líneas y esperar. Cambios pedidos: editar la spec, no reabrir la entrevista salvo que el cambio contradiga una D#.
9. **Cierre.** Estado en el roadmap si lo hay. `corte.md`: «spec aprobada, D1–Dn, no reabrir». Commit de `docs/`. «Siguiente: `/planear {ID}` en sesión nueva».

## Salida

- `{REQ_PATH}/brainstorming.md`, `spec.md`, `corte.md`
- Mockup en `docs/mockups/` si hay UI
- `GLOSSARY.md` actualizado si hubo término o ADR nuevo
