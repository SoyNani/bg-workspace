---
name: to-spec
description: "Sintetiza la entrevista de /iniciar en {REQ_PATH}/spec.md con la plantilla del método: sin volver a preguntar, solo síntesis de brainstorming.md y de la conversación. Adaptada de mattpocock/skills to-spec."
argument-hint: <ID>
---

Toma `{REQ_PATH}/brainstorming.md` (idea verbatim, terreno verificado, incógnitas y decisiones D#) más la conversación de esta sesión, y produce `{REQ_PATH}/spec.md`. **No entrevistes al arquitecto**: sintetiza lo que ya se decidió. Si una incógnita sigue abierta, va a spec §8 como dependencia, no como pregunta nueva.

`$ARGUMENTS` = `{ID}`. Sin ID: pedirlo. `{REQ_PATH}` según `docs/metodologia/flujos/_convenciones.md`. Si el ID está en un roadmap, su bloque define alcance y linaje.

## Proceso

1. Leer `brainstorming.md` completo. Leer el `GLOSSARY.md` del ecosistema (`docs/contexto/GLOSSARY.md`) y el del proyecto si existe: usar sus términos exactos y respetar sus ADRs. Si la spec necesita un término que no está ahí, proponerlo en la propia spec y anotarlo para `domain-modeling`.
2. Escribir la spec con la plantilla `docs/templates/spec.md` (o `spec-hijo.md` si el ID es hijo), en español de Colombia, tono de especificación: afirmativo, presente, nombres reales de campo, vista y botón. Título «Dónde: qué».
   - §1 Resumen: dos párrafos, primero el problema con la cifra que lo mide, después la solución y por qué esa.
   - §2 Resultado esperado: un bullet por cosa que la persona ve o hace. Son los que audita R1 y copia la ficha.
   - §3 Criterios: escenarios binarios con el dato real.
   - §5 Decisiones: copiar las D# del brainstorming con su número; la justificación se referencia, no se repite.
   - §6 Contratos: endpoints, tablas, permisos, eventos. **Sin rutas de archivo ni código**: envejecen; van al plan. Excepción: un fragmento que codifique una decisión mejor que la prosa (máquina de estados, shape, DDL), recortado a lo esencial.
   - §7 Despliegue: linaje de rama tal como se decidió en la primera ronda, SQL en orden, OPS, orden entre repos.
   - §8 Dependencias: REQ vivos que tocan lo mismo y quién va primero.
3. Self-review en una pasada: placeholders, contradicciones con alguna D#, alcance que creció respecto del brainstorming, «se debería» o «garantizar», rutas de archivo coladas. Corregir inline.
4. Guardar en `{REQ_PATH}/spec.md` con `Estado: borrador`. No publicar a ningún tracker. Presentar al arquitecto en cinco líneas y esperar su aprobación; con ella, `Estado: aprobada`.
