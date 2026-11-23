# Corte · {ID} · {YYYY-MM-DD}

Fase cerrada: {iniciar | planear | implementar | auditoria | post-auditoria | re-auditoria | qa}
Siguiente: `/{fase} {ID}` en sesión nueva
Linaje: nace de `{principal | feature/ID-BASE}` · Worktree: {ruta o «no creado»} · HEAD: {hash o «—»}
{Con Reparto por repo: una línea «Linaje» por repo, y los bloques «Hecho», «Bloqueo» y «Pendiente inmediato» repetidos bajo un título `## {repo}`; cada sesión escribe solo el de su repo}

Aprobado en esta sesión: {spec con D1–Dn | plan T1–Tn | veredicto | …}
Hecho: {una línea por bloque de trabajo con su evidencia: tests en verde, query ejecutada, pantalla vista}

Bloqueo: {si hay: acceso a datos caído, credencial faltante, decisión pendiente del arquitecto. Si no: «Ninguno»}
Pendiente inmediato: {la primera acción exacta de la siguiente sesión}

No reabrir: {decisiones, alcance, base de rama, commits que ya están cerrados}
