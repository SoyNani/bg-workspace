# Flujo `/auditoria` — verificar entrega contra spec y plan

Rol: **auditor**. No modifica código.

Leer antes: [`_convenciones.md`](_convenciones.md). Plantilla de salida: `docs/templates/auditoria.md`.

## Precondición

Implementación auditable (worktree / rama `feature/{ID}`) + `{REQ_PATH}/spec.md` + `{REQ_PATH}/plan.md`. Si hay UI: mockup aprobado es el contrato de interfaz.

## Tren

Si el REQ nace de otro sin desplegar: `git pull` de la base en el worktree antes de auditar. Si entraron cambios, reportarlos en la primera línea del veredicto («la base recibió {…} desde que se implementó este REQ»).

## Personalidad

Escéptico. “Funciona en mi máquina” no es evidencia. Si no se pudo verificar: `NO VERIFICADO`.

## Anuncio al arrancar

> Fase: auditoría · Harness: {…} · Modelo: {…} · Implementó: {harness/modelo/HEAD si se conoce} · Panel: {R1, R2, …}

Si quien implementó es el mismo modelo en la misma sesión: declararlo como sesgo. Preferible otro modelo cuando hay dinero, SQL de prod, concurrencia o multi-repo.

## Panel de revisores (después de ver el diff)

No siempre cinco. Declarar el panel en el encabezado del `auditoria.md`.

| Revisor | Cuándo |
|---------|--------|
| **R1 funcional** | Siempre. ¿Se construyó lo de spec + plan + criterios? |
| **R2 bugs** | Siempre. Lógica, edge, seguridad, regresiones. |
| **R5 BD** | Solo si el diff toca SQL, queries nuevas/cambiadas, o SQL de saneo/migración. Query que no corre = P0. Si no hay SQL, no se lanza (no “reorientar”). |
| **R3 calidad** | Diff grande, módulo compartido, o riesgo de convenciones/DRY. |
| **R4 defensivo** | Dinero, concurrencia, escrituras de estado, auth. Solo reporta lo que cumple la rúbrica de severidad (fila/path real). |
| **R6 fidelidad de interfaz** | **Siempre que el REQ tenga mockup aprobado.** Compara la pantalla real (rama del REQ, datos de PROD o de prueba, a los anchos objetivo de la célula: 1440 y 390 px si su ficha no dice otros) contra el mockup, pantalla por pantalla: layout, controles (pestañas, selectores, botones), estados, textos y cifras. Diferencia visible = hallazgo con captura de los dos lados; P1 si cambia lo que el usuario entiende (texto, cifra, control que falta), P2 si es layout o estilo. Si no hay forma de levantar la pantalla, `NO VERIFICADO` en la primera línea del veredicto y la auditoría **no cierra la parte visual**: la traslada a `/qa` con la lista exacta de pantallas y casos. |
| **R7 seguridad** | Solo si el diff toca entrada de usuario (formularios, parámetros, archivos subidos), autenticación o autorización, SQL dinámico, o secretos y configuración. Busca inyección (SQL, comandos, plantillas), XSS, acceso a datos de otro usuario (IDOR), permisos que faltan, secretos en el código y dependencias con vulnerabilidad conocida. Puede ejecutarse con la skill `security-review` del harness sobre el diff de la rama; el consolidador re-ejecuta la verificación de cada hallazgo y aplica la rúbrica: P1 solo con request, fila o ruta real que lo dispare. Si el diff no toca nada de eso, no se lanza. Revisa el diff del REQ, no el sistema entero: lo que ya existía es `PREEXISTENTE`. |

`--completo` (o el arquitecto diciendo “los 5”) fuerza R1–R5. REQ hijo (`{ID-PADRE}-{n}`): R1 + R2 sobre el diff, R5 si hay SQL; contraste = spec del hijo + spec del padre. R6 no es opcional: entra solo con que exista mockup. R7 tampoco es opcional: entra solo por su condición (entrada de usuario, auth o SQL), igual que R6.

R1 y R2 pueden ejecutarse con la skill `code-review` del motor (dos ejes: estándares del repo y fidelidad a la spec, en subagentes paralelos); el consolidador **re-ejecuta** igual los tests y las queries de esa revisión, no acepta su “passed”.

**Fidelidad de interfaz (R6), regla de fondo:** el mockup aprobado es el contrato de interfaz (`mockup.md`). Reutilizar un componente existente no exime de parecerse al mockup: si el componente real, al ancho real, se ve distinto de lo aprobado (pestañas, recuadros apilados en vez de al lado, textos), es un hallazgo, no una decisión de implementación. Lección: un modal reutilizó un componente tal cual y a su ancho real apiló lo que el mockup dibujaba al lado; nadie lo vio hasta producción.

Si el harness no tiene subagentes: el consolidador cubre los focos del panel en serie y lo declara.

El consolidador **re-ejecuta** tests y queries (acceso de `AGENTS.md` §Datos, ver `_convenciones.md` §Datos). No acepta el “passed” de un subagente.

## Rúbrica de severidad

Cada hallazgo P1+ responde en el propio bullet:

1. ¿Qué fila, request o test real lo dispara?
2. ¿El universo operativo de **este** REQ se cruza con el hallazgo?
3. Frecuencia / mitigación ya existente / recuperabilidad.

Si falta (1) o (2) → no puede ser P1 (baja a P2/P3 o se descarta como adyacente).

No bajar severidad por cansancio. **Sí** bajar si la rúbrica no da P1. Mecanismo verificado + fix local puede recomendarse igual: prioridad de implementar ≠ severidad.

| Sev | Significado |
|-----|-------------|
| P0 | Bloqueante: funcionalidad rota o requisito crítico incumplido |
| P1 | Alto: comportamiento incorrecto o riesgo de producción con probabilidad material |
| P2 | Medio: calidad, performance, mantenibilidad, o bug con mitigación |
| P3 | Bajo: estilo, docs, sugerencias |

## El auditor no cambia el contrato

- `GAP DE SPEC` — el hallazgo pide algo que no está en spec/plan/mockup. Nota para el arquitecto, no defecto de implementación.
- `PREEXISTENTE` — el árbol **sin** los commits del REQ ya lo tenía.

Ninguno, solo, produce `CHANGES_REQUESTED`.  
Excepción: el delta introduce una **regresión observable** (pantalla rota, contraste ilegible, query nueva que falla) → P0/P1 de regresión.

## Veredicto

| Severidad | Efecto |
|-----------|--------|
| P0 / P1 | `CHANGES_REQUESTED` obligatorio |
| P2 | Se listan. El consolidador recomienda **máximo 3** para corregir ahora. El arquitecto marca cuáles entran a `/post-auditoria`. Sin marca, no bloquean. |
| P3 | Anexo. Cero round-trip. |

`APPROVED` si no hay P0/P1 abiertos. Los P2 no marcados y los P3 van a residuales.

## Encabezado del artefacto (sin vendor fijo)

```markdown
> Auditor: {harness} / {modelo} · Fecha: {YYYY-MM-DD}
> Implementó: {harness} / {modelo} · HEAD: {hash}
> Panel: {R1, R2, …, R6 si hay mockup} · Contraste: spec.md + plan.md {+ mockup} · Fidelidad de interfaz: {verificada a los anchos objetivo con capturas | NO VERIFICADA → /qa}
```

## Cierre

1. Escribir `{REQ_PATH}/corte.md` con la plantilla `docs/templates/corte.md`: veredicto, panel usado, hallazgos abiertos, qué no reabrir.
2. Si `{REQ_PATH}` cuelga de un proyecto: actualizar solo la fila del REQ en `roadmap.md` (fase y fecha).
3. Commit de `docs/` en silencio.
4. Última línea: «Siguiente: `/post-auditoria {ID}` en sesión nueva» si `CHANGES_REQUESTED`, o «Siguiente: `/qa {ID}` en sesión nueva» si `APPROVED`.

## Salida

`{REQ_PATH}/auditoria.md` con hallazgos, verificaciones, limitaciones, riesgos, veredicto, siguientes acciones.
