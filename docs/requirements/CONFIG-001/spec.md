# CONFIG-001: Perfil: pedir el permiso de ubicación al iniciar la app y mostrar la latitud y la longitud en Configuración

> **Repos:** `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-19 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/CONFIG-001` · **Roadmap:** —
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite.

## 1. Resumen

En la app legacy, la página Información muestra la latitud y la longitud del teléfono. Con ese dato el usuario comprueba si el GPS funciona antes de usar rutero producción, que solo deja iniciar la visita a menos de 400 m de la bodega. Comercial y visual también usarán la ubicación. En la app Flutter no hay dónde ver esas coordenadas, y el permiso de ubicación solo se pide cuando un módulo la necesita. En iOS ni siquiera se puede pedir, porque la app no declara el texto del permiso.

La app Baguer empresa pide el permiso de ubicación en cada arranque, igual que hoy pide el de notificaciones. Perfil > Configuración muestra dos filas nuevas, «Latitud» y «Longitud», leídas del GPS del teléfono al abrir el perfil. Se reutiliza la lectura de ubicación que ya usa rutero producción y no se toca el back: mostrar el dato no requiere servidor.

## 2. Resultado esperado

- [ ] Al iniciar la app Baguer empresa, si el permiso de ubicación no está concedido, el sistema muestra su diálogo de permiso; en iOS, con el texto «Baguer usa tu ubicación para validar tus visitas en el rutero y mostrarte tus coordenadas en el perfil.».
- [ ] En Perfil > Configuración, entre «Notificaciones» y «Verificar actualizaciones», aparecen las filas «Latitud» y «Longitud», con su valor a la derecha y 6 decimales.
- [ ] Mientras se lee el GPS, cada fila muestra el indicador giratorio de «Verificar actualizaciones».
- [ ] Sin permiso, con el GPS apagado o sin lectura a tiempo, las filas quedan sin valor y sin mensaje.

## 3. Criterios de aceptación

1. Dado un teléfono Android con el permiso de ubicación sin conceder, cuando se abre la app Baguer empresa, entonces aparece el diálogo del sistema «¿Permitir que Baguer acceda a la ubicación de este dispositivo?», y la app continúa su arranque con cualquier respuesta.
2. Dado que el usuario respondió «No permitir» una vez en Android, cuando vuelve a abrir la app, entonces el diálogo aparece de nuevo.
3. Dado que el sistema ya bloqueó el diálogo (Android tras dos negativas, iOS tras la primera), cuando se abre la app, entonces no aparece ningún diálogo ni aviso propio, y la app arranca normal.
4. Dado un iPhone con el permiso sin decidir, cuando se abre la app, entonces el diálogo de iOS muestra el texto de D10.
5. Dado el permiso concedido y el GPS encendido en Bogotá, cuando se abre el perfil, entonces «Latitud» muestra `4.609710` y «Longitud» muestra `-74.081750`, o los valores reales del teléfono con 6 decimales.
6. Dado el permiso concedido, cuando se abre el perfil y la lectura tarda, entonces las dos filas muestran el indicador giratorio hasta que llega el valor o pasan 5 s.
7. Dado el permiso negado, el GPS apagado o una lectura que no llega en 5 s, cuando se abre el perfil, entonces «Latitud» y «Longitud» quedan sin valor y no sale ningún mensaje.
8. Dado el perfil abierto, cuando el teléfono se mueve, entonces los valores no cambian hasta que se sale del perfil y se vuelve a entrar.
9. Dada la app Baguer FactuYa (vendedor), cuando se abre la app o su perfil, entonces no se pide el permiso de ubicación al arrancar ni aparecen las filas «Latitud» y «Longitud».
10. Dado rutero producción, cuando se inicia una visita, entonces la validación de distancia a la bodega funciona igual que hoy.

## 4. Alcance

**Incluido:** pedir el permiso al arrancar la variante empresa, el texto del permiso en iOS y las filas «Latitud» y «Longitud» en Perfil > Configuración con sus estados de carga y sin dato.
**Excluido:** enviar o guardar la ubicación en el servidor (otro REQ); usar la ubicación en comercial y visual (otros REQ); refrescar los valores con el perfil abierto (como el legacy); mostrar la precisión en metros (decidido, D5); aviso propio cuando el permiso está bloqueado (D11); variante FactuYa (D8); ubicación en segundo plano (no se pidió).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Nace de `dev`. | `feature/CONFIG-001` en MobileBaguer sale de `origin/dev`. |
| D2 | Acotado: pedir el permiso y mostrar latitud y longitud en Perfil > Configuración. Usarla en rutero, comercial o visual va en otros REQ. | No se tocan los módulos que ya usan la ubicación. |
| D3 | Rama local `feature/CONFIG-001` en ConnectionAPI desde `origin/dev`, sin push. Tampoco se hace push del commit de `docs/`. | Nada se publica al remoto en este REQ sin orden de la arquitecta. |
| D4 | La app pide el permiso de ubicación al arrancar, como notificaciones (en cada arranque, D9). | La petición entra en el arranque de la app, junto a la de notificaciones, sin bloquear el arranque. |
| D5 | Perfil > Configuración muestra solo latitud y longitud con 6 decimales, leídas una vez al abrir el perfil, sin precisión ni refresco. | Una lectura al entrar al perfil; formato con 6 decimales y punto decimal. |
| D6 | Sin permiso, con GPS apagado o sin lectura a tiempo, los campos quedan vacíos, sin mensaje. | El perfil no muestra diálogos ni toasts por la ubicación. |
| D7 | Solo toca `flutter/MobileBaguer`. La ubicación se lee del GPS del teléfono con la lectura que ya existe en la app; no hay servicio nuevo. La rama de ConnectionAPI queda vacía. | Reutilizar el lector de ubicación de rutero producción; sin endpoint. |
| D8 | Solo en la variante Baguer empresa; FactuYa (vendedor) no cambia. | La petición al arrancar y las filas se condicionan a la variante empresa. |
| D9 | El permiso se pide en cada arranque mientras no esté concedido. | En cada arranque se consulta el estado y se pide si no está concedido. |
| D10 | Texto de iOS: «Baguer usa tu ubicación para validar tus visitas en el rutero y mostrarte tus coordenadas en el perfil.» | Se declara la clave de uso de ubicación «mientras se usa la app» en la configuración de iOS. |
| D11 | Igual que notificaciones: en cada arranque se pide el permiso. Si el sistema ya lo bloqueó, la petición no muestra nada y no hay aviso propio. | No se abre la configuración del teléfono ni se muestra un diálogo propio. |
| D12 | Dos filas nuevas después de «Notificaciones»: «Latitud» (icono `swap_vert`) y «Longitud» (icono `swap_horiz`), con el valor a la derecha. Mockup aprobado. | Dos ítems nuevos en la sección Configuración con el estilo de fila existente. |
| D13 | Mientras se lee el GPS (hasta 5 s), cada fila muestra el indicador giratorio de «Verificar actualizaciones». | Estado de carga en el perfil con el mismo indicador. |
| D14 | Revisa a D7 solo para el perfil: lee con precisión media (wifi o red) y tope de 5 s, sin la lectura de rutero. Rutero no cambia. | El lector del perfil pide la posición con precisión media y límite de 5 s; no usa `RuteroHelper`. |

Mockup: [`docs/mockups/CONFIG-001-ubicacion-perfil.html`](../../mockups/CONFIG-001-ubicacion-perfil.html).

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| Permiso de ubicación de iOS «mientras se usa la app» | `flutter/MobileBaguer` | nuevo: declaración con el texto de D10 |
| Permiso de ubicación de Android (precisa y aproximada) | `flutter/MobileBaguer` | sin cambio: ya declarado |
| Endpoints, tablas, procedimientos | — | sin cambio |

## 7. Despliegue

**Linaje:** `feature/CONFIG-001` nace de `dev` porque ningún REQ sin desplegar toca el perfil ni la ubicación. Tren: —.
**SQL / DDL:** sin SQL.
**Pre-requisitos operativos:** ninguno.
**Orden de deploy entre repos:** solo `flutter/MobileBaguer`. Es una versión nueva de la app; en iOS el texto del permiso solo llega con la nueva compilación.

## 8. Dependencias y deuda

- **Depende de:** nada.
- **Toca lo mismo que:** no se encontró REQ vivo sobre el perfil o el arranque. Las ramas personales sin fusionar de MobileBaguer (`Edwin-dev`, `Farit-dev`, `Mafe-dev`, `Santiago-dev`) no se pudieron comparar con `dev` (sin base común): POR CONFIRMAR si tocan el perfil.
- **Deuda documentada:** la rama `feature/CONFIG-001` de ConnectionAPI queda vacía (D3, D7). El envío periódico de la ubicación al servidor que hace el legacy no existe en Flutter.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-19 |
| Plan | aprobado, 2026-11-19 |
| Implementación | código completo (`83ed2d6e`), verificación en dispositivo pendiente |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
