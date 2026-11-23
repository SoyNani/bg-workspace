# Auditoría {ID} — {título corto del requerimiento}

> Auditor: {harness} / {modelo} · Fecha: {YYYY-MM-DD}
> Implementó: {harness} / {modelo} · HEAD: {hash}
> Panel: {R1, R2, …, R6 si hay mockup, R7 si hay entrada de usuario, auth o SQL} · Contraste: `spec.md` + `plan.md`{ + mockup si aplica}
> Base auditada:
> - `{worktree del repo}` (`{branch}` vs `{base}`)
> - `{worktree de otro repo}` si aplica

## Veredicto: APPROVED | CHANGES_REQUESTED

{Resumen ejecutivo corto. Explicar si el REQ cumple o no cumple y por qué, sin repetir aún el detalle de cada hallazgo.}

## Hallazgos

### P1 — {título breve y específico del hallazgo}

**Archivos:**
- `{ruta/archivo:línea}`
- `{ruta/archivo:línea}`
- `docs/requirements/{ID}/spec.md` §{sección relevante}

**Qué pasa:** {explicación concreta del comportamiento observado}

**Impacto real:** {qué se rompe, qué inconsistencia introduce o qué criterio incumple}

**Por qué importa:** {contexto del riesgo si no es obvio}

**Fix esperado:** {corrección esperada en términos funcionales o técnicos}

---

### P2 — {título breve y específico del hallazgo}

**Archivos:**
- `{ruta/archivo:línea}`
- `docs/requirements/{ID}/plan.md` Task {N}

**Qué pasa:** {explicación}

**Impacto real:** {impacto}

**Fix esperado:** {arreglo esperado}

---

### P3 — {hallazgo menor o deuda observable}

**Archivos:**
- `{ruta/archivo:línea}`

**Qué pasa:** {explicación}

**Impacto real:** {impacto bajo o residual}

**Fix sugerido:** {mejora opcional o de bajo riesgo}

## Verificaciones ejecutadas

- Revisión estática focalizada en:
  - `{servicio, controller, componente, query, cron, etc.}`
  - `{otro elemento}`
- Validación sintáctica:
  - `{comando}`
  - `{comando}`
- Pruebas ejecutadas:
  - `{suite o test 1}`
  - `{suite o test 2}`
- Validación contra BD real:
  - `{query ejecutada con su resultado}` o `no aplicó`

## Resultado de pruebas

- `{resultado resumido de tests}`
- `{resultado resumido de validaciones}`

{Si una validación no pudo ejecutarse, decirlo aquí con claridad.}

## Limitaciones de verificación

- {qué no pudo verificarse y por qué}
- {qué queda pendiente de validar en dev/staging/prod}

## Riesgos residuales

1. {riesgo residual 1}
2. {riesgo residual 2}

---

# Correcciones post-auditoría

> Completar esta sección solo cuando se ejecute `/post-auditoria`.

## Mapeo Hallazgo → Cambio → Archivo(s) → Evidencia

| # | Sev | Cambio aplicado | Archivo(s) | Evidencia |
|---|---|---|---|---|
| P1 | {P1/P2/P3} | {qué se corrigió} | `{archivo}` | {test, query, screenshot, diff} |

## Pruebas ejecutadas

- `{suite o comando}`
- `{suite o comando}`

## Riesgos residuales

1. {riesgo residual después de la corrección}

---

# Re-auditoría final

> Completar esta sección solo cuando se ejecute `/re-auditoria`.

## Hallazgo → Estado → Evidencia

| # | Sev | Hallazgo | Estado | Evidencia |
|---|---|---|---|---|
| P1 | {P1/P2/P3} | {título corto} | ✅ Resuelto / ❌ Persiste | {commit, test, query, diff} |

## Pruebas ejecutadas (re-auditoría)

- `{suite o comando}`
- `{suite o comando}`

## Verificaciones y limitaciones

- {qué se verificó}
- {qué no pudo verificarse}

## Riesgos residuales (post-corrección)

1. {riesgo residual final}

## Veredicto final: APPROVED | CHANGES_REQUESTED

{Cierre final de la re-auditoría.}
