# {ID-PADRE}-{n}: {Dónde: qué cambia}

> **Proyecto:** {repo} · **Autor:** {arquitecto} · **Fecha:** {YYYY-MM-DD} · **Estado:** {borrador | aprobada | implementada}
> **Padre:** [`{ID-PADRE}`](../{ID-PADRE}/spec.md) — {título del padre} · en producción desde {fecha} | aún en `feature/{ID-PADRE}`
> **Tracker:** subtarea de {ID-PADRE} · **Rama:** `feature/{ID-PADRE}-{n}` sobre `{principal | feature/{ID-PADRE}}`
> Hereda las decisiones del padre (spec §5) salvo lo que este documento modifica.

## 1. Por qué

{Dos a cuatro líneas: qué se observó en producción o qué pidió el negocio. Tono de especificación.}

## 2. Cambios respecto del padre

### Agregado
- [ ] {Resultado esperado nuevo, en lenguaje funcional, estilo de `spec.md (bloque «Estilo obligatorio»)` §2}

### Modificado
| Bullet del padre (literal) | Queda así |
|---|---|
| «{texto exacto del bullet de {ID-PADRE} §2}» | «{texto nuevo}» |

### Eliminado
- «{texto exacto del bullet que deja de aplicar}» — motivo: {…}

(Si una sección no aplica, dejarla con «Nada».)

## 3. Criterios de aceptación del cambio

1. {Escenario observable y binario, estilo de `spec.md (bloque «Estilo obligatorio»)` §3}

## 4. Modelo de datos y contratos (solo lo que cambia)

{Tablas, columnas, endpoints o reglas que este hijo agrega o modifica. Si nada: «Sin cambios de datos ni contratos».}

## 5. Cambios en código (por repo)

| Repo | Archivo | Propósito |
|---|---|---|

## 6. Despliegue

**Linaje de ramas:** `feature/{ID-PADRE}-{n}` nace de `{principal | feature/{ID-PADRE}}` (motivo: {padre en producción | padre sin desplegar}).
{SQL y orden si aplica; si no: «Sin SQL».}

## 7. Estado de implementación

| Ítem | Estado |
|---|---|
| Rama | {…} |
| Auditoría | {…} |
| Registrado en el padre (§Cambios posteriores) | {sí, fecha} |
