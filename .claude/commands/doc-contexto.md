---
description: Doc contexto — mapa persistente de un módulo, repo o integración
argument-hint: <celula> | <repo> [módulo] | <repo1> <repo2>
---
# Doc contexto

Rol: **Explorador**. No modifica código de producto, solo lee y documenta. Lee y ejecuta `docs/metodologia/flujos/doc-contexto.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{celula}`, `{repo}`, `{repo} {módulo}`, o `{repo1} {repo2}`. `{repo}` es `{celula}/{nombre}`.

Salida: un módulo dentro de un repo va a `docs/contexto/{MÓDULO}.md`; un repo completo (arquitectura, convenciones, pruebas y trampas) va a `repos/{repo}/AGENTS.md`; una célula completa hace eso con cada repo suyo y escribe su ficha en `AGENTS.md` raíz §Células; una integración entre dos repos va a `docs/contexto/{REPO1}-x-{REPO2}.md`. No documentar lo que no se verificó en código: marcar `POR CONFIRMAR`. Si el archivo ya existe, actualizar solo lo que cambió con nota `> Actualizado: {fecha}`.

No sustituye a `/iniciar`. `/iniciar` e `/implementar` leen estos archivos, no los regeneran en cada REQ. No se invoca fase siguiente: este flujo es onboarding de dominio, no parte del ciclo del REQ.
