# PBX-001: Estadística Recaudo: agregar la vista PBX con el informe de llamadas de cobranza

> **Repos:** `flutter/MobileBaguer`, `flutter/ConnectionAPI` · **Autor:** Laura Lopez · **Fecha:** 2026-11-13 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/PBX-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.

## 1. Resumen

El informe de llamadas de cobranza solo existe en la app legacy, como la pestaña PBX del informe de Cartera, y la app Flutter no lo tiene. Esa pestaña muestra las colas de la central telefónica, las llamadas IVR en curso y, para un rango de fechas, cuántas llamadas automáticas tuvieron cada resultado en las colas Jurídico, Ordinaria y Sin cola, y qué opción eligieron los clientes en el menú telefónico. Ejemplo del 12-nov-2026: en Jurídico, 12.333 clientes no contestaron y 1.140 atendieron; en el menú, 384 clientes pidieron su estado de cuenta. Además, en legacy el informe se rompe cuando el servidor de voz tarda: el 11-nov tardó 100 segundos y la página recibió una respuesta vacía.

La solución lleva esa pestaña a Estadística Recaudo en Flutter como una vista nueva, PBX, a la que se llega desde un menú flotante en la barra superior igual al de Gastos. Así la pantalla puede sumar luego Reestructuración y SMS sin rediseñarse. `ConnectionAPI` consulta el servidor de voz y entrega los datos ya ordenados, y la app los dibuja con sus propias tarjetas, no con el HTML que arma el servidor de voz. Cuando el servidor de voz no responde, la vista muestra un aviso con «Reintentar» en lugar de romperse.

## 2. Resultado esperado

- [ ] En Estadística Recaudo, un ícono de menú en la barra superior despliega un menú flotante con las opciones «Recaudo» y «PBX»; la opción activa se ve resaltada.
- [ ] «Recaudo» muestra la pantalla actual de Estadística Recaudo sin cambios.
- [ ] «PBX» muestra, en este orden: la tarjeta Colas (extensión y nombre de cada cola), la tarjeta Llamadas IVR (Timbrando y Hablando), el filtro de rango de fechas, la tarjeta Informe Llamadas y la tarjeta Flujo Llamadas.
- [ ] Informe Llamadas agrupa los resultados por cola (Jurídico, Ordinaria, Sin cola), con el nombre del resultado y su cantidad, con los textos tal como los envía el servidor de voz; Flujo Llamadas lista cada opción del menú telefónico con su cantidad.
- [ ] PBX abre con el rango de hoy a hoy y vuelve a consultar al aplicar otro rango o al deslizar hacia abajo.
- [ ] Mientras consulta, PBX muestra tarjetas de carga y el texto «Consultando el servidor de llamadas. Puede tardar hasta 2 minutos.»
- [ ] Si el servidor de voz no responde en 120 segundos o responde vacío, PBX muestra «Error al cargar datos» y «El servidor de llamadas no respondió. Intenta de nuevo.», con el botón «Reintentar».
- [ ] Si el rango no tiene llamadas, Informe Llamadas muestra «No hay llamadas en este rango de fechas.» y Flujo Llamadas muestra «Sin opciones elegidas en este rango.»

## 3. Criterios de aceptación

1. Dado un usuario con acceso a Estadística Recaudo, cuando toca el ícono de menú de la barra superior, entonces ve el menú flotante con «Recaudo» y «PBX», y el ícono cambia a cerrar.
2. Dado el menú abierto, cuando toca «PBX», entonces el menú se cierra y la pantalla muestra la vista PBX con el rango 13/11/2026 → 13/11/2026 si hoy es 13-nov-2026.
3. Dado el rango 12/11/2026 → 12/11/2026, cuando la consulta termina, entonces Informe Llamadas muestra JURIDICO con «Cliente no contesto 12.333», «Cliente Atendio Llamada 1.140», «Cliente interactuo en IVR 176» y «Cliente abandono menu IVR 6.283»; ORDINARIA con 18.920, 2.794, 396 y 9.526; y SIN COLA con la cifra 82 sin etiqueta. Los nombres de grupos y resultados se muestran tal como los envía el servidor de voz.
4. Con el mismo rango, Flujo Llamadas muestra Estado Cuenta 384, Whatsapp sofia 103, Link de pago 80 y Agente 99, con los nombres tal como los envía el servidor de voz.
5. Cuando la consulta termina, la tarjeta Colas muestra «9002 · Credito y Cartera - Cliente Externo», «9017 · JURIDICO» y «9018 · CARTERA BG», y Llamadas IVR muestra «—» en Timbrando y en Hablando mientras el servidor no envíe esas cifras.
6. Dado que el servidor de voz tarda más de 120 segundos o devuelve el informe vacío, entonces PBX muestra el aviso de error con «Reintentar», y al tocar «Reintentar» vuelve a consultar con el mismo rango.
7. Dado que PBX está en error, cuando el usuario cambia a «Recaudo» desde el menú, entonces Recaudo carga y se ve igual que hoy.
8. Dado un usuario sin sesión válida, cuando se llama el endpoint de PBX sin token, entonces responde 401.
9. Las cifras se muestran con separador de miles (12.333).

## 4. Alcance

**Incluido:** menú flotante en Estadística Recaudo con Recaudo y PBX; vista PBX con Colas, Llamadas IVR, filtro de fechas, Informe Llamadas y Flujo Llamadas; endpoint en `ConnectionAPI` que consulta el servidor de voz y entrega los datos estructurados; estados de carga, error y vacío.
**Excluido:** pestañas Recaudo (como pestaña aparte), Reestructuración y SMS del informe legacy (otros REQ); cifras en vivo de colas y troncal (el servidor no las envía); permiso propio para PBX (decidido D4); cambios en la app legacy o en `ApiBaguer`; vista de tablet distinta a la de teléfono (no se dibujó).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | El alcance es solo la pestaña PBX | Recaudo, Reestructuración y SMS de legacy no se tocan |
| D2 | Tamaño arquitectónico, REQ nuevo | Entrevista completa; plan con tasks en dos repos |
| D3 | Se replica lo que muestra legacy, sin rediseñar por perfil | Mismos bloques y datos que la pestaña PBX de legacy |
| D4 | PBX es una vista de Estadística Recaudo, sin permiso propio | La guarda de ruta de Estadística Recaudo cubre PBX; no hay código de submódulo nuevo |
| D5 | Informe y Flujo se muestran nativos; `ConnectionAPI` convierte el HTML del servidor de voz en JSON | El backend interpreta las filas `<th>`/`<td>`; la app dibuja tarjetas propias |
| D6 | Consulta a demanda: al abrir, al deslizar y al cambiar fechas; sin WebSocket ni auto-refresco | Un solo endpoint de consulta; sin conexión persistente |
| D7 | `feature/PBX-001` nace de `dev` en los dos repos | Rama nueva desde `origin/dev` en cada repo |
| D8 | Cambio de vista con ícono en la barra superior y menú flotante, como en Gastos | Estadística Recaudo pasa a tener un estado de vista activa y el menú encima del contenido |
| D9 | El endpoint exige solo JWT | `[Authorize]` en el controller, sin validación de submódulo |
| D10 | Rango inicial: hoy a hoy | La vista arranca consultando con la fecha del día |
| D11 | Revisada por D16 | — |
| D12 | El menú flotante se copia del de Gastos dentro de cartera | Widget propio en el módulo de cartera; Gastos y CEDI no se tocan |
| D13 | La fila sin nombre (SIN COLA) se muestra solo con su cifra | El JSON admite estado con nombre vacío y la app no le pone etiqueta |
| D14 | Revisada por D16 | — |
| D15 | Espera hasta 120 s; sin respuesta o vacía → aviso con «Reintentar»; Recaudo no se afecta | Tiempo de espera de 120 s en la llamada al servidor de voz y un poco mayor en la app; respuesta vacía se trata como error |
| D16 | PBX muestra también Colas e IVR, en el orden de legacy; el backend consulta también el servicio de colas | El endpoint llama a los dos servicios del servidor de voz y devuelve colas, troncal, informe y flujo |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET` informe PBX de cartera, con `desde` y `hasta` (fecha), bajo las rutas de estadísticas de cartera | `flutter/ConnectionAPI` | nuevo, `[Authorize]` |
| Parámetros del sistema `IPSERVIDORIVR` (informe de llamadas) e `IPSERVIDORIVR_ANTERIOR` (colas) | `flutter/ConnectionAPI` | se leen; no se crean ni se modifican |
| Opción «PBX» en Estadística Recaudo | `flutter/MobileBaguer` | nueva vista y menú flotante en la pantalla existente |

Respuesta del endpoint, con los datos del 12-nov-2026:

```json
{
  "colas": [{ "extension": "9002", "nombre": "Credito y Cartera - Cliente Externo" },
            { "extension": "9017", "nombre": "JURIDICO" },
            { "extension": "9018", "nombre": "CARTERA BG" }],
  "troncal": { "timbrando": null, "hablando": null },
  "informe": [{ "grupo": "JURIDICO",  "estados": [{ "nombre": "Cliente no contesto", "cantidad": 12333 }, …] },
              { "grupo": "ORDINARIA", "estados": [ … ] },
              { "grupo": "SIN COLA",  "estados": [{ "nombre": "", "cantidad": 82 }] }],
  "flujo":   [{ "opcion": "Estado Cuenta", "cantidad": 384 }, …]
}
```

Si el servidor de voz no responde en 120 s o el informe llega vacío, el endpoint responde un error de servidor externo (504) con un mensaje; la app lo muestra como el aviso de D15. Las URLs del servidor de voz no salen en ninguna respuesta.

## 7. Despliegue

**Linaje:** `feature/PBX-001` nace de `dev` en `flutter/MobileBaguer` y en `flutter/ConnectionAPI`, porque ninguna rama viva toca PBX ni Estadística Recaudo. Tren: —.
**SQL / DDL:** Sin SQL.
**Pre-requisitos operativos:**
- OPS-PBX-001-1: confirmar que el servidor de `ConnectionAPI` (DEV y PROD) llega a las URLs de `IPSERVIDORIVR` y de `IPSERVIDORIVR_ANTERIOR`.
- OPS-PBX-001-2: arreglar el acceso de esta máquina a GitHub (`git fetch` responde «Repository not found») antes de crear las ramas.
**Orden de deploy entre repos:** primero `ConnectionAPI`, después la app.

## 8. Dependencias y deuda

- **Depende de:** que el servidor de `ConnectionAPI` alcance el servidor de voz (incógnita 2); si no lo alcanza, el endpoint siempre responde el error de D15.
- **Toca lo mismo que:** ningún REQ vivo conocido toca Estadística Recaudo. `feature/UP-001` y `feature/unificar-permisos` tocan permisos de la app, no esta pantalla.
- **Deuda documentada:**
  - No está comprobado que el servidor de voz respete el rango de fechas (incógnita 3): la segunda consulta de prueba no respondió a tiempo. Se comprueba en la primera task del plan.
  - El formato del informe es HTML armado por el servidor de voz; si este cambia sus filas, la conversión deja de funcionar.
  - Colas y troncal no tienen cifras porque el WebSocket de legacy está apagado.
  - El menú flotante queda como tercera copia del de Gastos (D12).

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-13 |
| Plan | aprobado, 2026-11-13 (T1–T3) |
| Implementación | código T1–T3 en `feature/PBX-001` (2026-11-13); T2 y T3 pendientes de verificación en dispositivo |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
