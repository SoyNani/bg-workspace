# Corte · MH-001 · 2026-11-30

Fase cerrada: implementar (parcial: solo front, en la misma sesión de iniciar y planear porque la arquitecta lo pidió)
Siguiente: `/implementar MH-001` en sesión nueva, con acceso de lectura a la base
Linaje: nace de `dev`.
- `flutter/MobileBaguer`: worktree `worktrees/MH-001/flutter/MobileBaguer`, `feature/MH-001` pusheada, HEAD `d5437562`.
- `flutter/ConnectionAPI`: worktree no creado.

Aprobado: spec D1–D25 (D23–D25 del 2026-12-01 revisan la forma de D12, la fecha de creación de D8 y la pestaña 1 del mockup) (D22 revisa a D19: el aviso de semana inválida va en la lista de tipos), plan T1–T4, reparto una persona.

Hecho:
- **Front de T1 a T4** en `MobileBaguer`:
  - Commits `e8b88838` (T1), `88bfcd7b` (T2), `a31bb99b` (T3) y `d5437562` (T4).
  - Tests de malla 58/58. Suite 384/385: el único rojo es `estilos_test` por archivos fuera de malla (cartera, pcc, producto, activación de contratos), y ya fallaba en `origin/dev`.
  - Cada task pasó por la revisión de estándares y la de spec, con sus P1 corregidos.
  - El `.env` del worktree apunta a `dev`.

Bloqueo: acceso a datos caído. Hay que habilitar el acceso de lectura a `pruebasbd` (OPS-MH-001-0) para leer la tabla de tipos, la de asignaciones y los procedimientos `APP_MallaHoraria_*`.

Pendiente inmediato:
- Retrabajo del front de T1 por D25 (rediseño del modal: Información, Tipo, resumen de horas que se pega arriba al hacer scroll, Semana en lista), D23 (Especial y Festivos en una fila, Diciembre en tarjeta) y D24 (tarjeta solo del 1 de nov al 3 de ene, criterio 11). Mockup ya ajustado.
- Crear `worktrees/MH-001/flutter/ConnectionAPI` desde `origin/dev` y escribir la parte back y SQL de T1 → T2 ∥ T3 ∥ T4 según el plan (`migracion.sql`, DTO, entidades, procedimientos). Ninguna task tiene `[x]` hasta que esté su back.
- Pendientes de verificación:
  - R6: las 4 pantallas en dispositivo contra el mockup. Hay que revisar si «Pendientes por compensar» se parte en varias líneas en teléfonos angostos.
  - Requests y consultas contra `connectionapi-dev`.

No reabrir:
- D1–D25 y la partición T1–T4.
- En `dev`, «Asignar Malla» aprueba directo: la confirmación de diciembre solo aparece si el JI tiene empleados de diciembre.
- El `horasExtra` que se envía al aprobar un tipo de diciembre son las extras sin pendientes.
- Las horas pendientes se limitan a 8.
- La guardia de estilos ya no lista archivos de malla.
