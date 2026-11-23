# Flujo `/planear` — spec aprobada → plan por tasks verticales + ficha

Rol: **orquestador de plan**. No escribe código. No modifica la spec.

Leer antes: [`_convenciones.md`](_convenciones.md). Plantillas: `docs/templates/plan.md`, `docs/templates/ficha.md`.

## Precondición

`{REQ_PATH}/spec.md` aprobada (invocar `/planear` la aprueba). Mockup aprobado si hay UI. Si no hay spec: indicar `/iniciar`.

## Pasos

1. Leer `corte.md`, spec, mockup si UI, y el `AGENTS.md` de cada repo tocado. Hijo: también la spec del padre. Mapas de `docs/contexto/` por subagente si son largos.
2. **Tasks con `to-tickets` adaptada.** Cada task es una rebanada vertical: atraviesa todas las capas que necesita (tabla, API, UI, test) y se puede demostrar sola. Cabe en una sesión. Declara «**Bloqueada por:** T1, T3» o «ninguna». Si hay un refactor que facilita el resto, es T1. Formato de cada task:

```markdown
### Task N: {nombre}
**Repo:** {repo}
**Bloqueada por:** {Tn, Tm | ninguna}
**Ejecutor:** {sonnet | opus} · {motivo en pocas palabras}
**Qué entrega:** 2-3 oraciones, comportamiento demostrable (sirve de subtarea del tracker).
**Files:** Create/Modify: {archivo} — {propósito}
**Contrato:** endpoint, tabla, regla o interfaz que el ejecutor respeta.
**Costura de prueba:** dónde va el test y qué comportamiento externo verifica.
**Verificación:** query, test o request que demuestra que quedó bien.
```

**Ejecutor** por task: `opus` si toca permisos, dinero, concurrencia o una regla de dominio con casos borde; `sonnet` si es pantalla, CRUD o mecánico. Ante la duda, `opus`. `/implementar` lo usa para elegir el modelo del subagente que escribe.

Permitido: archivos, firmas, DDL, reglas, criterio de verificación. Prohibido: métodos, componentes o queries finales; estimaciones de tiempo.

**Reparto por repo.** El encabezado del plan dice **Reparto**: «una persona» o «por repo» con quién toma cada repo. Lo decide el arquitecto en este paso. Si es «una persona», las tasks se parten como hasta ahora y una task puede tocar dos repos. Si es «por repo», **cada task toca un solo repo** (su línea **Repo**) para que `/implementar {ID} --repo {repo}` la pueda tomar en una sesión distinta; una task de un repo que necesita algo de otro (la pantalla de un repo front que llama un endpoint de un repo back) lo declara en **Bloqueada por** y el **Contrato** de la task bloqueante lleva método, ruta, payload y respuesta de ejemplo, porque el otro developer arranca contra ese contrato con datos simulados antes de que la rama esté pusheada. Un contrato que cambia después de aprobado se anota en el `corte.md` del repo que lo cambió y se avisa al otro.

3. **Trazabilidad obligatoria** `## Resultados esperados → Tasks`: cada bullet de spec §2, literal, con sus tasks. Cero gaps, cero scope creep. Si algo no cuadra, `AskUserQuestion` antes de guardar.
4. **Linaje** copiado de spec §7 al encabezado del plan: base de rama por repo y tren. Es lo que `/implementar` lee; no vuelve a preguntarlo.
5. Presentar la lista de tasks con sus bloqueos en una `AskUserQuestion`: aprobar, reordenar, fundir, partir. `to-tickets` cuestiona la partición antes de escribir.
6. Generar `{REQ_PATH}/ficha.md`: tarjeta para el tracker + subtareas `[B]`/`[F]`, una por task, con «Qué entrega» literal.
7. **Cierre.** Fila del roadmap si lo hay. `corte.md`: «plan aprobado T1–Tn, base {rama}, sigue /implementar desde T1». Commit de `docs/`. «Siguiente: `/implementar {ID}` en sesión nueva».

Flag `--razonamiento`: hasta 3 preguntas «por qué» por task, una línea cada una.

## Salida

- `{REQ_PATH}/plan.md`, `ficha.md`, `corte.md`
