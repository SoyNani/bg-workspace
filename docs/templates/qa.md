# {ID} · Validación pre-deploy

> Para el developer que valida y despliega. No es la spec.
> Auditoría: {APPROVED · fecha} · HEAD: {repo `hash`, repo `hash`}
> {Si la auditoría no está APPROVED: banner de borrador.}

## 1. Qué es

{Máximo 5 líneas: qué se implementa, en qué módulo, para qué. Qué NO toca.}

## 2. Qué levantar

| Repo | Rama | Base | HEAD |
|------|------|------|------|
| `{repo}` | `feature/{ID}` | `{principal}` (`{hash}`) | `{hash}` |

```bash
# {repo}
git fetch origin && git checkout feature/{ID}
{instalar dependencias y compilar: solo lo necesario}
{comando de tests del delta, o "sin suite local"}
```

- **Env nuevas:** {ninguna | lista}
- **Permisos:** {ninguno nuevo | cuál asignar al tester}
- **Mockup:** {ruta o "no hay UI"}

### 2b. Qué se hizo

**{repo}:**
- {endpoint / pantalla / tabla / job} — {una frase}

## 3. SQL — ejecutar o no

{Opción A:} Este REQ no toca esquema ni datos. No ejecutar nada.

{Opción B:}

| Paso | Cuándo | Archivo | BD | Verificación |
|------|--------|---------|-----|--------------|
| 1 | **Antes** de cualquier binario | `migracion.sql` | `{base}` | `{SELECT …}` → esperado: {…} |
| 2 | **Después** del deploy | `saneo.sql` | `{…}` | Paso 1 del script (COUNT) y anotar el número |

Prohibido desplegar `{cron/web}` si el SELECT del paso 1 no cuadra.

## 4. Orden de deploy

| # | Acción |
|---|--------|
| 1 | {SQL columnas / “nada de SQL”} |
| 2 | Deploy `{repo}` |
| 3 | {segundo repo o “listo”} |
| 4 | {saneo si aplica} |

**Rollback:** {una línea}.

## 5. Visto bueno (queries)

Ejecutar **después** del SQL (si hubo) y **antes** de dar el merge por cerrado. Si no dan, no hay merge.

```sql
-- {qué demuestra}
{SELECT copy-paste}
-- Esperado ({fecha}): {forma o cifra}
```

{Si es solo UI: checks observables, sin SQL inventado.}

## 6. Casos mínimos

**Acceso:** {URL} · {menú} · permiso {…} · usuario {… o “solicitar”}

1. **{Happy path del problema original}.** {pasos} → {resultado}
2. **{Regresión que no debe volver}.** …
3. **{Error / 422}.** …
4. **{Gotcha de UI o dato legado}.** …

{Máximo 8. No recorrer todos los criterios de la spec.}

## 7. Gotchas

- {Lo que parece bug y no lo es}
- {No modificar ventas/planes reales de clientes; IDs de PROD son visuales}

## 8. No reabrir

- {Excluido del spec §4}
- Si ves {X}, no es de este ticket ({REQ hermano o deuda}).

## 9. Para tomar el módulo

**{repo}:**
- **Leer en orden:** `{archivo}` — {qué es} (máximo 5)
- **No tocar:** `{archivo}` — {motivo}

**Qué falta para cerrar:** {PR por repo · OPS · deploy · REQ que depende de este}
