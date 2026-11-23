# Contratos de fase — metodología spec-driven

Fuente de verdad de cada fase. Cualquier modelo que lea este directorio puede ejecutar el flujo. Los comandos de `.claude/commands/` son adaptadores delgados.

Convenciones compartidas, leer primero: [`_convenciones.md`](_convenciones.md)

Antes del primer REQ de un workspace: montar el taller, [`../TALLER.md`](../TALLER.md) (repos, `AGENTS.md`, mapas, acceso a la base de datos).

| Flujo | Contrato | Produce |
|---|---|---|
| `/roadmap` | [roadmap.md](roadmap.md) | `docs/proyectos/{PREFIJO}-{slug}/roadmap.md` |
| `/iniciar` | [iniciar.md](iniciar.md) | `brainstorming.md` + `spec.md` (+ mockup si UI); o roadmap si son varios |
| `/planear` | [planear.md](planear.md) | `plan.md` + `ficha.md` |
| `/implementar` | [implementar.md](implementar.md) | código verificado en `feature/{ID}` + `[x]` |
| `/auditoria` | [auditoria.md](auditoria.md) | `auditoria.md` con veredicto |
| `/post-auditoria` | [post-auditoria.md](post-auditoria.md) | correcciones P0/P1 |
| `/re-auditoria` | [re-auditoria.md](re-auditoria.md) | verifica lo abierto hasta APPROVED |
| `/qa` | [qa.md](qa.md) | `qa.md` para el developer; cierre documental |
| `/fix` | [fix.md](fix.md) | ajuste ≤ 3 archivos |
| `/mockup` | [mockup.md](mockup.md) | HTML en `docs/mockups/` |
| `/doc-contexto` | [doc-contexto.md](doc-contexto.md) | mapa de módulo o `AGENTS.md` de repo |
| `/retomar` | [retomar.md](retomar.md) | fase actual y siguiente paso, desde `corte.md` |

Cada fase cierra con `corte.md` y recomienda sesión nueva; la regla y el desempate están en `_convenciones.md`. `/doc-contexto` no escribe `corte.md`.
