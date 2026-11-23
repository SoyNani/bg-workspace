# Flujo `/fix` — ajuste post-entrega

Rol: **ejecutor**. Quirúrgico.

Leer antes: [`_convenciones.md`](_convenciones.md).

Motor: la skill `diagnosing-bugs` (reproducir, minimizar, hipótesis, instrumentar, corregir) cuando el ajuste es un bug, no solo un cambio cosmético.

## Califica como fix

| Sí | No (redirigir a `/iniciar`) |
|----|-----------------------------|
| Color, margen, label, typo | Campo nuevo de BD |
| ≤ 3 archivos de producto (tests, docs y `plan.md` no cuentan) y sin lógica nueva | Endpoint o ruta nueva |
| Bug menor descubierto post-entrega | Cambia comportamiento o no estaba en la spec |

Si no califica: “Este ajuste requiere `/iniciar {descripción}`. Referencia al REQ original: {ID}.”

## Pasos (si califica)

1. Misma rama `feature/{ID}` o `fix/{ID}`.
2. Sección “Ajustes post-entrega” al final de `{REQ_PATH}/plan.md`.
3. Si es un bug: `diagnosing-bugs` — reproducir, minimizar el caso, plantear hipótesis, instrumentar si hace falta, corregir sobre la causa, no el síntoma.
4. Implementar, verificar, commit y push en la misma rama. No abrir auditoría formal. El arquitecto valida.

Los fixes no requieren `/auditoria`.

## Cierre

1. Escribir `{REQ_PATH}/corte.md` con la plantilla `docs/templates/corte.md`: ajuste hecho, evidencia, qué no reabrir.
2. Si `{REQ_PATH}` cuelga de un proyecto: actualizar solo la fila del REQ en `roadmap.md` (fecha del ajuste).
3. Commit de `docs/` en silencio.

Última línea del reporte: «Sesión cerrada. El arquitecto valida el ajuste. Si cambió lo que el developer prueba, `/qa {ID}` en sesión nueva. Si no, no hay fase que invocar».
