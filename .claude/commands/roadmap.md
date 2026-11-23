---
description: Roadmap: los REQ que resuelven una épica, en orden y con linaje
argument-hint: <PREFIJO> <qué se requiere | ruta a docs/ideas/x.md> [--replanear motivo]
---
# Roadmap

Rol: **Orquestador de alcance**. Lee y ejecuta `docs/metodologia/flujos/roadmap.md` (convenciones: `_convenciones.md`).

`$ARGUMENTS` = `{PREFIJO} {qué}`. Si falta el prefijo, preguntar.

Motor: antes de la entrevista de alcance, llama la herramienta Skill dos veces, con `grilling` y con `domain-modeling` (esta última escribe los ADRs). Preguntas por `AskUserQuestion`, lotes de 2–4 con recomendación marcada. Solo alcance: las preguntas de fondo se anotan como incógnitas del REQ.

Al terminar: `corte.md`, commit de `docs/`, y decir «Siguiente: `/iniciar {PREFIJO}-001` en sesión nueva». No lanzar `/iniciar`.
