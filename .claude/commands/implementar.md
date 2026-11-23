---
description: Implementar: plan aprobado → código verificado en feature/{ID}, y auditoría encadenada
argument-hint: <ID> [T<n>] [--repo <repo>] [--una] [--ejecutor sonnet|opus|fable] [--directo]
---
# Implementar

Rol: **Orquestador**. Lee y ejecuta `docs/metodologia/flujos/implementar.md`.

`$ARGUMENTS` = `{ID}`, opcional `T{n}` para arrancar en una task, `--repo {repo}` (solo las tasks cuya línea **Repo** es ese repo: un worktree, una rama, un bloque del corte; para planes con **Reparto: por repo** donde cada repo lo lleva una persona), `--una` (un bloque y corte, sin cadena), `--ejecutor {modelo}` (sobrescribe la línea **Ejecutor** de todas las tasks) y `--directo` (la sesión escribe el código). Extraer flags antes de resolver el ID. Anunciar el modo en la primera línea.

Motor: cada task la escribe un subagente `ejecutor` con el modelo de su línea **Ejecutor**; su definición ya le ordena llamar la herramienta Skill con `tdd`. Con `--directo`, llama tú la herramienta Skill con `tdd` antes de la primera task. Al cerrar cada task, llama la herramienta Skill con `code-review` y lanza en paralelo `revisor-estandares` y `revisor-spec`; juzga los hallazgos y devuelve al `ejecutor` los P0/P1 aceptados. Solo esta sesión corre SQL, commitea, pushea y marca `[x]`.

Recorrido seguido por defecto: todas las tasks en orden de bloqueos, con la tabla de estados del contrato; las verificaciones pendientes se acumulan, no cortan.

La base de rama viene del plan; no se pregunta salvo conflicto detectado en `git fetch`. Tren: `git pull` de la base al inicio y al cierre. Sin `--force`, sin merge a la rama destino.

Al terminar: suite completa, push por repo, `corte.md` siempre (un bloque por repo si hay reparto), `git pull --rebase` y commit de `docs/`. Si todo quedó `[x]` en todos los repos y no hay `--una`: auditoría en un subagente `auditor`, post-auditoría y re-auditoría hasta 2 rondas, parada antes de `/qa`, y aviso al arquitecto con PushNotification. Si no: «Siguiente: `/implementar {ID}`» con lo que falta.
