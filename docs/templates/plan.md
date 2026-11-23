# Plan · {ID} · {Dónde: qué}

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** {`docs/mockups/{ID}-{slug}.html` o «no aplica»} · **Aprobado:** {fecha o pendiente}
> **Linaje:** `feature/{ID}` nace de `{principal | feature/ID-BASE}` por repo: {repo → base}. Tren: {lista o «—»}.
> **Repos:** {…} · **Depende de:** {REQ o rama, o «ninguna»}
> **Reparto:** {una persona | por repo: `{repo}` → {quién}, `{repo}` → {quién}}

## Restricciones

- {regla de no regresión}
- {contrato de BD o de API que no se toca}
- {lo que la spec excluye y este plan tampoco hace}

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «{…}» | T1, T3 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1 | — | {…} |
| 2 | T2, T3 | T2 ∥ T3 | {…} |

---

### Task 1: {nombre}
**Repo:** {repo}
**Bloqueada por:** ninguna
**Ejecutor:** {sonnet | opus} · {motivo: «pantalla», «regla de permisos», …}
**Qué entrega:** {2-3 oraciones: comportamiento demostrable cuando la task cierra. Va literal a la subtarea del tracker.}
**Files:** Create/Modify: `{ruta}` — {propósito}
**Contrato:** {endpoint con método y ruta, tabla y columnas, regla o interfaz que el ejecutor respeta}
**Costura de prueba:** {dónde va el test y qué comportamiento externo verifica; si el repo no tiene harness, «verificación manual: …»}
**Verificación:** {query, test o request concreto que demuestra que quedó bien}
- [ ] Hecha · evidencia: {…}

### Task 2: {nombre}
**Repo:** {…}
**Bloqueada por:** T1
**Ejecutor:** {…}
{…}

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| OPS-{ID}-1 | {DDL en PROD, credencial, cron} | arquitecto | antes |

## Riesgos residuales

- {lo que el plan no cubre y por qué}
