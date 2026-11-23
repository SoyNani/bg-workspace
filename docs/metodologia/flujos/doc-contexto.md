# Flujo `/doc-contexto` — mapa persistente de un módulo o repo

Rol: **explorador**. No modifica código de producto. Solo lee y documenta.

Leer antes: [`_convenciones.md`](_convenciones.md).

Este flujo **no es un reemplazo de `/iniciar`**. Es el onboarding del dominio: cómo funciona hoy un repo, un módulo o una integración, para que cualquier modelo (Claude, Codex, Grok) arranque sin redescubrir el negocio.

## Entradas

```txt
usa el flujo /doc-contexto para {celula}
usa el flujo /doc-contexto para {repo} {módulo}
usa el flujo /doc-contexto para {repo1} {repo2}
```

- Si el módulo viene como nombre y no como ruta: buscarlo en el repo antes de preguntar.
- Un módulo dentro de un repo → `docs/contexto/{MÓDULO}.md`.
- Un repo completo (mapa de arquitectura, convenciones y trampas de todo el repo) → `repos/{repo}/AGENTS.md`, con secciones **Convenciones**, **Pruebas** y **Trampas**.
- Una célula completa (`{celula}` sin repo) → lo anterior para cada repo suyo, y su ficha en `AGENTS.md` raíz §Células.
- Dos repos/integración → `docs/contexto/{REPO1}-x-{REPO2}.md`.

## Restricciones

- No documentar lo que no se verificó en código. Marcar `POR CONFIRMAR`.
- Si el archivo ya existe: leerlo, actualizar solo lo que cambió, nota `> Actualizado: {fecha}`.

## Exploración

Usar subagentes si el harness los tiene; si no, cubrir los focos en serie.

- **Repo completo:** arquitectura/stack · convenciones · pruebas · trampas · BD · integraciones y flujos.
- **Módulo:** backend · frontend · datos y dependencias.
- **Integración:** quién llama · quién responde.

Preferir diagramas ASCII/mermaid. Consultar BD real (acceso de `AGENTS.md` §Datos) si el módulo toca tablas.

## Estructura mínima (módulo)

```markdown
# {Repo} / {Módulo}
## Qué hace este módulo
## Actores
## Endpoints / rutas
## Lógica de negocio (paso a paso)
## Base de datos
## Frontend (si aplica)
## Dependencias
## Casos edge conocidos
## Archivos clave
```

## Estructura mínima (repo completo, `AGENTS.md`)

```markdown
# {Repo} — Memoria
## Resumen general
## Stack técnico
## Arquitectura (diagrama ASCII)
## Base de datos (conexiones + tablas principales)
## Estructura de código
## Convenciones
## Pruebas
## Trampas
## Integraciones externas
## Flujos principales
## Archivos clave
```

## Estructura mínima (integración)

```markdown
# {Repo1} x {Repo2} — Cómo interactúan
## Diagrama de comunicación
## Quién llama a quién y cuándo
## Endpoints involucrados
## Autenticación entre sistemas
## Datos que se intercambian
## Flujo completo paso a paso
## Puntos de falla conocidos
```

## Ficha de la célula en `AGENTS.md` raíz

`repos/{repo}/AGENTS.md` tiene el detalle de cada repo; la raíz tiene el resumen de la célula, que se carga en cada sesión. Al documentar una célula o uno de sus repos, crear o actualizar en la misma pasada su ficha en `AGENTS.md` raíz §Células, con los campos que ese archivo define. Máximo 12 líneas por célula y solo lo verificado; lo demás queda `POR CONFIRMAR`.

## Relación con el resto del método

`/iniciar` y `/implementar` **leen** estos archivos. No los regeneran en cada REQ. Si el módulo cambió de verdad, se vuelve a correr `/doc-contexto` sobre el mismo path.

Cuando `/doc-contexto` se corre solo, cierra con `> Actualizado: {fecha}` en el mapa. No escribe `corte.md`.
