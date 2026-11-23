# Flujo `/re-auditoria` — verificar las correcciones, las rondas que hagan falta

Rol: **auditor**. No modifica código. No reabre el diseño.

Leer antes: [`_convenciones.md`](_convenciones.md).

## Precondición

Correcciones de `/post-auditoria` ya aplicadas.

## Mandato estrecho

1. Verificar **solo** los hallazgos que el post-auditoría debía cerrar (P0/P1 + P2 marcados).
2. Regresiones **introducidas por las correcciones**: P0/P1 → `CHANGES_REQUESTED`; P2/P3 → residuales, no reabren.
3. Hallazgos nuevos del código original: residuales, salvo **P0** (roto, query que no corre, criterio de aceptación escrito incumplido).
4. **Sin tope de rondas.** El ciclo `/post-auditoria` → `/re-auditoria` se repite hasta `APPROVED`; cada ronda la invoca el arquitecto. Cada re-auditoría se numera (`Re-auditoría 1`, `Re-auditoría 2`, …) y verifica solo lo que la ronda anterior dejó abierto más las regresiones que introdujeron las correcciones de esa ronda; nunca vuelve a auditar el REQ entero.
5. **Aviso de estancamiento, no freno:** si un mismo P0/P1 sigue abierto después de dos rondas, decirlo en la primera línea del veredicto con su causa aparente (corrección incompleta, hallazgo mal planteado, spec ambigua) y recomendar una salida: corregir de nuevo, reformular el hallazgo, cambiar de modelo implementador, o reabrir la spec con `/iniciar`. El arquitecto decide; el flujo no se detiene solo.
6. Segunda opinión de otro modelo = **auditoría nueva** que el arquitecto pide, no una re-auditoría más.

## Pasos

1. Diff real de las correcciones (commits de post-auditoría vs HEAD auditado).
2. Hallazgo por hallazgo: estado Resuelto / No resuelto / NO VERIFICADO + evidencia (test re-ejecutado, lectura de código, query por el acceso de `AGENTS.md` §Datos).
3. Actualizar `{REQ_PATH}/auditoria.md` con sección **Re-auditoría N** (numerada); la que emite `APPROVED` se titula además «final».
4. Veredicto: `APPROVED` si no queda P0/P1 abierto.

NUNCA aprobar con P0 o P1 abierto.

## Cierre

1. Escribir `{REQ_PATH}/corte.md` con la plantilla `docs/templates/corte.md`: veredicto de esta ronda, qué queda abierto, qué no reabrir.
2. Si `{REQ_PATH}` cuelga de un proyecto: actualizar solo la fila del REQ en `roadmap.md` (fase y fecha).
3. Commit de `docs/` en silencio.
4. Última línea: «Siguiente: `/post-auditoria {ID}` en sesión nueva» si sigue `CHANGES_REQUESTED`, o «Siguiente: `/qa {ID}` en sesión nueva» si `APPROVED`.

## Salida

Veredicto, archivos auditados, pruebas, mapeo Hallazgo → evidencia, riesgos residuales, siguientes acciones (OPS, `/qa`, merge).
