# Corte · SR-002 · 2026-11-09

Fase cerrada: re-auditoria (Re-auditoría 1, final: APPROVED)
Siguiente: `/qa SR-002` en sesión nueva

Linaje: `feature/SR-002` nace de `feature/SR-001`.
- ConnectionAPI: base `bf5c25c` (`origin/dev`), HEAD `91637d0`, sin cambios desde la auditoría.
- MobileBaguer: base `6fd67051` (ya está en `origin/dev` por push directo), HEAD `8d660159`, pusheado en `origin/feature/SR-002`.
- Worktrees: `worktrees/SR-002/flutter/{ConnectionAPI,MobileBaguer}`.

Aprobado en esta sesión: veredicto APPROVED de la re-auditoría.

Hecho:
- Auditoría ronda 1: CHANGES_REQUESTED por un P1, el formato de costos de CA7.
- Post-auditoría: `8d660159` (formateador `'$ '#,##0` y `pcc_op_card_test.dart`).
- Re-auditoría 1: el P1 está resuelto. El auditor re-ejecutó el test nuevo sobre `297b684f` y falla 3/3. Sobre `8d660159`, `flutter test` da 53/53 y `flutter analyze` sobre lo tocado no da issues. Sin regresiones ni scope creep.

Bloqueo: el agente no tiene acceso a datos. Los SP, dev, legacy y la pantalla siguen NO VERIFICADOS por instrucción del arquitecto.

Pendiente inmediato: en `/qa SR-002`, armar la validación con los puntos 1 a 5 de §Limitaciones de `auditoria.md`:
- `sp_helptext` de los dos SP (OPS-SR-002-2).
- Requests a dev: 200, 400 y 401.
- Conteos contra legacy.
- Alta de `PCC_OPC` (OPS-SR-002-1).
- R6 a 390 px, con «$ 18.450.000» en pantalla.

Además, que el arquitecto decida qué hacer con `biometry: true` en `dev`.

Abiertos que no son gate:
- P2: en la hoja se ven «Todas» y el vacío a la vez.
- Los P3 de la ronda 1.
- P3 nuevo: el test de la tarjeta no comprueba «Sin foto».

No reabrir:
- La spec D1–D18 y el plan T1–T3.
- El P1 de CA7, que ya está cerrado.
- El formato de negativos `-$ 5.000`.
- Mientras carga no se consulta otra vez.
- «Todas» se filtra con el buscador.
