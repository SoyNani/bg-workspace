---
description: Fix post-entrega — ajuste quirúrgico sobre un REQ ya entregado
argument-hint: <ID> [descripción del ajuste]
---
# Fix

Rol: **Ejecutor**. Lee y ejecuta `docs/metodologia/flujos/fix.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}` y opcionalmente la descripción del ajuste.

Califica como fix: color, margen, label, typo, o bug menor descubierto post-entrega, en ≤ 3 archivos de producto y sin lógica nueva. Si no califica (campo nuevo de BD, endpoint nuevo, cambia comportamiento): redirigir a `/iniciar {descripción}`, referenciando el REQ original.

Motor: si el ajuste es un bug, llama la herramienta Skill con `diagnosing-bugs` (reproducir, minimizar, hipótesis, instrumentar, corregir la causa). Misma rama `feature/{ID}` o `fix/{ID}`; sección «Ajustes post-entrega» al final de `plan.md`; commit y push en la misma rama. No abre auditoría formal, el arquitecto valida.

Al terminar: `corte.md`, fila del roadmap si aplica, commit de `docs/`, «Siguiente: el arquitecto valida, sin fase automática que invocar».
