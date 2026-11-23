# Workspace AppBaguer

Workspace para trabajar las apps de Baguer con el flujo spec-driven: del requerimiento (REQ) al código auditado, con IA. Trae el **método**: fases, agentes, skills y plantillas de documentos. **Este repo no versiona código**: cada célula agrupa sus repos en `repos/`, y cada uno conserva su propio remoto.

| Célula | Qué es | Front | Back |
|---|---|---|---|
| `legacy` | App interna original (Xamarin) | `legacy/App` | `legacy/ApiBaguer` |
| `flutter` | Migración de la app interna a Flutter | `flutter/MobileBaguer` | `flutter/ConnectionAPI` |
| `quac` | App QUAC v2 para clientes de crédito (proyecto AQ) | `quac/app-quac-v2` | `api-quac-v2`, fuera de este workspace |

```
appbaguer-workspace/
├── AGENTS.md              qué tiene cada célula, arquitectura e infraestructura: Claude lo lee al arrancar
├── celulas.conf           los repos de cada célula
├── .claude/               comandos (/implementar…), agentes y skills
├── bin/                   instalar.sh · metodologia-indice.sh
├── docs/
│   ├── requirements/{ID}/ spec.md · plan.md · auditoria.md · qa.md · corte.md
│   ├── proyectos/         roadmaps de proyectos con varios REQ
│   ├── contexto/          mapas por módulo y GLOSSARY.md
│   ├── mockups/           contratos de interfaz (HTML)
│   ├── templates/         plantillas de cada documento
│   └── metodologia/       qué hace cada fase (flujos/) y cómo montar el workspace (TALLER.md)
├── repos/{celula}/{nombre}/   clones de los repos (ignorados)
└── worktrees/{ID}/{celula}/{nombre}/  ramas feature/{ID} de cada REQ (ignorados)
```

## Puesta en marcha

Los repos ya están en `repos/` en esta máquina. En una máquina nueva, `bin/instalar.sh` los clona desde `celulas.conf`.

1. Completa `AGENTS.md`: `grep -n '{{\|POR CONFIRMAR' AGENTS.md` muestra lo pendiente.
2. Abre `claude` y corre `/doc-contexto legacy`, `/doc-contexto flutter` y `/doc-contexto quac`. Crean el `AGENTS.md` de cada repo y actualizan la ficha de la célula.
3. Haz la verificación de `docs/metodologia/TALLER.md`.
4. Primer commit del workspace y primer `/iniciar` o `/roadmap`.

## Fases

| Fase | Comando | Produce | Quién |
|---|---|---|---|
| Proyecto (varios REQ) | `/roadmap PREFIJO <qué se necesita>` | `roadmap.md` con los REQ en orden | Arquitecto |
| Entrevista y spec | `/iniciar APP-012 <idea>` | `spec.md` (+ mockup si hay pantalla) | Arquitecto |
| Plan | `/planear APP-012` | `plan.md` con tasks y bloqueos, `ficha.md` | Arquitecto |
| Retomar | `/retomar APP-012` | La fase actual y el siguiente comando | Developer |
| Implementar | `/implementar APP-012` | Rama `feature/APP-012` por repo, tasks con evidencia | Developer |
| Auditar | `/auditoria` → `/post-auditoria` → `/re-auditoria` | `auditoria.md` hasta APPROVED | Developer |
| QA | `/qa APP-012` | `qa.md`: qué levantar, SQL, visto bueno, casos | Developer |
| Ajuste posterior | `/fix APP-012` | Cambio de ≤ 3 archivos, sin lógica nueva | Quien tenga el REQ |

Apoyo: `/mockup` corre dentro de `/iniciar` cuando hay pantalla y `/doc-contexto` documenta una célula o un módulo. Con un plan **Reparto: por repo**, cada developer corre `/implementar APP-012 --repo flutter/ConnectionAPI` en su sesión.

Cada fase cierra escribiendo `corte.md` y recomienda sesión nueva. Detalle de cada una: `docs/metodologia/flujos/`.

Los REQ de la célula `quac` usan el prefijo `AQ` (por ejemplo `/iniciar AQ-032 <idea>`). Su repo trabaja con `develop` como rama por defecto, tiene CI en GitHub Actions y fija Flutter con fvm (`fvm flutter …`).

## Reglas

| Regla | Por qué |
|---|---|
| PROD es solo lectura | El SQL de un REQ va en `migracion.sql` y lo aplica quien despliega |
| Sin `push --force`, sin `reset --hard`, sin merge directo a la rama principal | Siempre PR |
| No modificar `spec.md` ni `plan.md` aprobados | Si un supuesto resulta falso, parar la task y reportar |
| Nada se marca `[x]` sin evidencia | Test corrido, query ejecutada o pantalla vista en esa sesión |
| Sin claves ni datos personales reales en `docs/` | El repo es del equipo, no una copia de PROD |
| No crear comandos ni skills en `~/.claude/` con el nombre de uno de aquí | El global tapa al del proyecto |

## Qué no trae

Acceso a base de datos, MCP, tracker ni hooks: dependen de cada proyecto. Se agregan en `.mcp.json` y `.claude/settings.json`, y el acceso a datos se documenta en `AGENTS.md` §Datos.

## Origen

Derivada de `ecommerce-workspace`, sin enlace automático: un cambio del flujo allá no llega aquí solo. Las skills vienen de [mattpocock/skills](https://github.com/mattpocock/skills) y varias están modificadas para el método: **no corras `npx skills update`**.
