# Flujo `/post-auditoria` — correcciones

Rol: **ejecutor**. No reabre el brainstorming ni cambia el alcance.

Leer antes: [`_convenciones.md`](_convenciones.md) y `{REQ_PATH}/auditoria.md`.

## Precondición

`auditoria.md` con `CHANGES_REQUESTED`.

## Qué se corrige

- Todos los **P0 y P1**.
- Los **P2 que el arquitecto marcó** (o los “máximo 3 recomendados” si el arquitecto dijo “corrige lo recomendado”).
- P3: solo si el fix es de una línea y no ensucia el diff. No son gate.

Si un P2/P3 no aplica: justificarlo con evidencia. No “resolver P2/P3 dentro del alcance” por defecto.

## Pasos

1. Añadir en `{REQ_PATH}/plan.md` una sección “Correcciones de auditoría”.
2. Implementar solo en los repos del REQ, worktree existente.
3. Pruebas por hallazgo. Preferible mutación: revertir el arreglo y ver el test rojo, luego restaurar.
4. Mapeo en `auditoria.md` (o sección al final): Hallazgo → Cambio → Archivo(s) → Evidencia.
5. Commit por hallazgo (o bloque) y push de la misma rama al cerrar.

## Cierre

1. Escribir `{REQ_PATH}/corte.md` con la plantilla `docs/templates/corte.md`: hallazgos corregidos, evidencia, qué no reabrir.
2. Si `{REQ_PATH}` cuelga de un proyecto: actualizar solo la fila del REQ en `roadmap.md` (fase y fecha).
3. Commit de `docs/` en silencio.
4. Última línea: «Siguiente: `/re-auditoria {ID}` en sesión nueva».

## Salida

Archivos tocados, pruebas, riesgos residuales, pendientes justificados.
