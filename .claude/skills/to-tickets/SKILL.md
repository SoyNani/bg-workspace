---
name: to-tickets
description: "Parte spec.md en tasks verticales (bala trazadora) con «Bloqueada por», y las escribe en {REQ_PATH}/plan.md con la plantilla del método. Adaptada de mattpocock/skills to-tickets."
argument-hint: <ID>
---

# To Tickets → tasks del plan

Parte el trabajo de `{REQ_PATH}/spec.md` en **tasks**: rebanadas verticales, cada una declarando qué tasks la **bloquean**. Se escriben en `{REQ_PATH}/plan.md` con la plantilla `docs/templates/plan.md`. No se publica a ningún tracker: la ficha de `/planear` las lleva al tracker después.

`$ARGUMENTS` = `{ID}`. `{REQ_PATH}` según `_convenciones.md`.

## Proceso

### 1. Contexto

Spec completa, `corte.md`, mockup si hay UI, `AGENTS.md` de cada repo tocado. Términos del `GLOSSARY.md`; respetar sus ADRs. Un subagente explora el código de la zona si hace falta y devuelve diez líneas.

Buscar oportunidades de **prefactorizar**: «haz fácil el cambio, luego haz el cambio fácil». Si existe, es la T1.

### 2. Rebanadas verticales

<vertical-slice-rules>
- Cada task atraviesa todas las capas que necesita (tabla, API, UI, test): vertical, nunca «primero todo el backend».
- Una task cerrada se puede demostrar o verificar sola.
- Cada task cabe en una sesión con contexto fresco.
- La prefactorización va primero.
- Con **Reparto: por repo** en el plan, cada task toca un solo repo (línea **Repo**); la frontera entre repos se cruza por **Bloqueada por** y un **Contrato** con payload y respuesta de ejemplo.
</vertical-slice-rules>

Cada task declara **Bloqueada por**: las tasks que deben cerrar antes. Sin bloqueos = puede empezar ya. Marcar en la tabla «Orden» cuáles se pueden paralelizar.

**Refactor ancho, la excepción.** Un cambio mecánico cuyo radio de impacto cruza todo el repo (renombrar columna, retipar símbolo compartido) no cabe en una rebanada verde. Secuenciarlo como **expandir–contraer**: T1 agrega la forma nueva junto a la vieja sin romper nada; T2..Tn migran los call sites por lotes (por paquete o directorio), cada lote bloqueado por T1 y en verde porque la forma vieja sigue; Tn+1 borra la vieja, bloqueada por todos los lotes.

### 3. Formato de cada task

```markdown
### Task N: {nombre}
**Bloqueada por:** {Tn, Tm | ninguna}
**Qué entrega:** 2-3 oraciones, el comportamiento de punta a punta que esta task hace funcionar, desde la persona que lo usa. Va literal a la subtarea del tracker.
**Files:** Create/Modify: `{ruta}` — {propósito}
**Contrato:** endpoint, tabla, regla o interfaz que el ejecutor respeta.
**Costura de prueba:** dónde va el test y qué comportamiento externo verifica. Preferir costuras existentes; la más alta posible; idealmente una.
**Verificación:** query, test o request que demuestra que quedó bien.
- [ ] Hecha · evidencia:
```

Permitido: archivos, firmas, DDL, reglas. Prohibido: métodos, componentes o queries finales; estimaciones de tiempo.

### 4. Cuestionar al arquitecto

Presentar la lista numerada: título, bloqueada por, qué entrega. Una sola `AskUserQuestion` con opciones: aprobar · demasiado gruesa · demasiado fina · fundir {…} · partir {…} · bloqueos mal. Iterar hasta que apruebe.

### 5. Escribir

`{REQ_PATH}/plan.md` completo: encabezado con linaje copiado de spec §7, tabla «Resultados esperados → Tasks» con los bullets de §2 literales (cero gaps, cero scope creep), tabla «Orden» con paralelismo, las tasks, tasks OPS y riesgos residuales. No tocar la spec.
