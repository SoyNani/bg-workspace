# {ID}: {Dónde: qué}

> **Repos:** {…} · **Autor:** {arquitecto} · **Fecha:** {YYYY-MM-DD} · **Estado:** {borrador | aprobada | implementada}
> **Nace de:** `{principal | feature/ID-BASE}` · **Rama:** `feature/{ID}` · **Roadmap:** {`docs/proyectos/…/roadmap.md` o «—»}
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.

**Estilo obligatorio.** Título «Dónde: qué» (el módulo o pantalla real, dos puntos, el cambio observable; si nace de un bug, el síntoma), redactado en términos simples. No adornes una idea sencilla con metáforas o frases rebuscadas solo para sonar más elegante. Tono de especificación: afirmativo, presente, tercera persona, nombres reales de campo, vista y botón; nunca «se debería», «garantizar», «robusto». Sin rutas de archivo ni código: eso va al plan. Sin estimaciones de tiempo.

## 1. Resumen

{Dos párrafos. Primero el problema en lenguaje de operación: quién lo sufre, qué hace hoy, qué cifra lo mide. Después la solución y por qué esa y no otra.}

## 2. Resultado esperado

- [ ] {Lo que la persona ve o puede hacer, en lenguaje funcional. Un bullet por resultado. Estos bullets son los que audita R1 y los que copia la ficha.}

## 3. Criterios de aceptación

1. {Escenario observable y binario: dado…, cuando…, entonces… Con el dato real si existe.}

## 4. Alcance

**Incluido:** {…}
**Excluido:** {lo que alguien podría esperar y no va, con el motivo en tres palabras.}

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | {copiada del brainstorming, misma numeración} | {impacto técnico en una línea} |

## 6. Contratos

{Una línea por cosa que se crea o cambia: endpoint con método y ruta lógica, tabla con columnas nuevas, permiso, evento, job. Cómo se conectan si son varios repos. Sin rutas de archivo.}

| Qué | Repo | Cambio |
|---|---|---|
| `{endpoint | tabla | permiso}` | {repo} | {nuevo | modificado: qué} |

## 7. Despliegue

**Linaje:** `feature/{ID}` nace de `{base}` porque {…}. Tren: {lista si aplica, o «—»}.
**SQL / DDL:** {orden exacto o «Sin SQL»}. El DDL va en `migracion.sql` y lo aplica quien despliega.
**Pre-requisitos operativos:** OPS-{ID}-1 {…}
**Orden de deploy entre repos:** {…}

## 8. Dependencias y deuda

- **Depende de:** {REQ o rama, y qué pasa si no está}
- **Toca lo mismo que:** {REQ vivo que edita los mismos archivos, y quién va primero}
- **Deuda documentada:** {…}

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | {aprobada, fecha} |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
