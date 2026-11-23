---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## Dónde vive el modelo en este método

Un solo archivo por ámbito, con **glosario arriba y ADRs abajo**, plantilla `docs/templates/GLOSSARY.md`:

- `docs/contexto/GLOSSARY.md` → ecosistema: lo que aplica a más de una célula. Se crea con la primera entrada, no antes.
- `docs/proyectos/{PREFIJO}-{slug}/GLOSSARY.md` → un proyecto con roadmap. Se crea con la primera entrada, no antes.

No hay `GLOSSARY-MAP.md` ni `docs/adr/`: los ADRs van numerados dentro del `GLOSSARY.md` de su ámbito (`ADR-NNN · fecha · título`), y una revisión es una entrada nueva con «Revisa a:», nunca una edición. Antes de escribir un término o ADR, decidir el ámbito: si condiciona a más de un proyecto, es del ecosistema.

Todo en español de Colombia. Términos del glosario con la columna «No confundir con» en vez de `_Avoid_`.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen. Formato: tabla del glosario en `docs/templates/GLOSSARY.md` (una fila: término, significa, no confundir con). Reglas de [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md): definiciones de una o dos frases, opinadas, solo términos del dominio.

La sección Glosario no lleva detalles de implementación: define qué ES cada cosa. Las decisiones van en la sección ADR del mismo archivo, nunca mezcladas en el glosario. Ninguna de las dos es spec ni borrador.

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Formato: bloque ADR de `docs/templates/GLOSSARY.md` (contexto, decisión, consecuencias, revisa a), fechado. Numerar leyendo el mayor `ADR-NNN` del archivo. Criterios de cuándo, abajo; brevedad de [ADR-FORMAT.md](./ADR-FORMAT.md).
