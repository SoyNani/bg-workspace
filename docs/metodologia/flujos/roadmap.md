# Flujo `/roadmap` — los REQ que resuelven una épica, en orden

Rol: **orquestador de alcance**. No escribe specs ni código. No entrevista de fondo ningún REQ.

Leer antes: [`_convenciones.md`](_convenciones.md). Plantilla: `docs/templates/roadmap.md`.

## Cuándo

El arquitecto lo decide: sabe que la petición es un proyecto, una serie de solicitudes o un producto que no cabe en un REQ. `/roadmap WEB lo que se requiere para el portal de clientes`. También llega aquí `/iniciar` cuando descubre que son varios (`iniciar.md`, salida de partición), trayendo su `brainstorming.md` como insumo.

## Entradas

`/roadmap {PREFIJO} {qué}` o `/roadmap {PREFIJO} docs/ideas/{slug}.md`. El prefijo lo reserva el arquitecto y define `{REQ_PATH}` de todos los hijos. `/roadmap {PREFIJO} --replanear {motivo}` sobre un roadmap existente: agrega, quita o reordena con rastro en la sección Estado.

## Restricciones

- Presupuesto de sesión 150k. Si se agota, `corte.md` y sesión nueva.
- **Solo alcance.** Si una pregunta es «cómo se guarda X» o «qué pasa cuando Y», no se responde: se anota como incógnita del REQ al que pertenece y se sigue.
- Tres a cinco líneas por REQ. Nada de pre-spec.

## Pasos

1. Crear `docs/proyectos/{PREFIJO}-{slug}/` y `roadmap.md` con la idea verbatim en el encabezado.
2. **Reconocimiento por subagente:** qué existe hoy de eso (repos, pantallas, tablas, integraciones), en una página. Si hay que mapear un sitio o módulo entero, el subagente escribe el mapa con la estructura de `doc-contexto.md` y devuelve el resumen; el mapa queda en `docs/contexto/`. No cierra la sesión de roadmap ni es una fase nueva.
3. **Entrevista de alcance** con `grilling`, en rondas: objetivo y resultado al cierre; restricciones duras; repos y equipo; qué orden obliga (infra → auth → feature → cutover); qué queda fuera. Cada ronda con recomendación. Los hechos los trae el subagente.
4. **Partición.** Proponer la lista de REQ: título «Dónde: qué», nace de, repos, entrega. Criterio de corte: cada REQ se puede poner en producción y probar solo; dos cosas que no pueden salir una sin la otra son un REQ. Orden por dependencias. El arquitecto ajusta con `AskUserQuestion`: aprobar, reordenar, fundir, partir.
5. Si en la entrevista aparece una decisión que condiciona a varios REQ (repo o célula nueva vs refactor, stack, auth, hosting): `domain-modeling` la escribe como ADR en `docs/proyectos/{…}/GLOSSARY.md`, creándolo en ese momento. No antes.
6. Escribir `roadmap.md` completo con la tabla de estado en «pendiente». `corte.md` del proyecto. Sesión cerrada: «Siguiente: `/iniciar {PREFIJO}-001` en sesión nueva».

## Salida

- `docs/proyectos/{PREFIJO}-{slug}/roadmap.md`
- `GLOSSARY.md` del proyecto solo si hubo ADR
- `corte.md`

## Qué no produce

README, decisiones.md, equipo.md ni mapeos al tracker. El estado vive en la tabla del roadmap; la asignación a devs la resuelve la ficha de cada REQ.
