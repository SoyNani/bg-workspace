# GLOSSARY · SR proyecto

> Glosario y decisiones que condicionan a más de un REQ. Las entradas no se editan: se agregan nuevas que revisan a las viejas.

## Glosario

| Término | Significa | No confundir con |
|---|---|---|
| PCC Corte (`PCC_COR`) | Consulta de solo lectura de los proyectos de producción que están en la etapa de corte, abiertos o cerrados por rango de fechas. En legacy es «Producciones en Corte», código `PCCC`. | Insumos Corte (`PKCO`): picking de insumos al taller, que sí escribe |
| PCC Op por Cerrar | Consulta de solo lectura de las órdenes de producción pendientes de cierre, con su resumen. Código legacy `PCCO`. | Cierres OP (`OP_CRR`/`CIOP`): marca OP como auditadas y ya existe en Flutter |
| Cierres OP (`OP_CRR`) | Consulta de las OP cerradas en un rango, con margen y cumplimiento, donde quien tiene permiso las marca como auditadas (`COP1`) o crea una tarea de auditoría en Taskmania (NotiTarea, `COP2`). Código legacy `CIOP`. Vive en el módulo PCC. | PCC Op por Cerrar: las OP que aún no cierran, solo lectura |
| En espera (`PCC_ESP`) | Consulta de solo lectura de las referencias en espera, por marca, género y tipo de espera (Congelado o Zona Franca), con stock y días de traslado. Código legacy `ENES`. Va en Producto, y su código sigue el patrón `PCC_XXX` de ADR-002 aunque no es una pantalla de PCC. | Cierres OP y PCC Op por Cerrar: tratan órdenes de producción, no referencias en espera |
| ShowRoom | Menú de la app legacy cuyas pantallas se migran al módulo Producto de MobileBaguer. | Módulo PCC de MobileBaguer (Tracking, Rutero, Cierres OP) |

## Decisiones (ADR)

### ADR-001 · 2026-11-09 · ConnectionAPI reusa los SP y tablas de legacy sin modificarlos
**Contexto:** las dos células comparten la base de datos y la app legacy seguirá viva. Si se cambia un SP `APP_SR*`, se rompe la pantalla legacy que lo usa.
**Decisión:** ConnectionAPI llama los mismos SP que usa `legacy/ApiBaguer`. Si falta algo, se crea un SP nuevo con nombre propio. Ningún SP que use legacy se altera.
**Consecuencias:** se mantiene la paridad de datos entre las dos apps y legacy no corre riesgo. Se heredan las rarezas de los SP, como números que llegan como texto, y la conversión se hace en ConnectionAPI. Aplica a SR-001 y SR-002.
**Revisa a:** —

### ADR-002 · 2026-11-09 · Las pantallas PCC del menú ShowRoom van en el módulo Producto, no en el módulo PCC
**Contexto:** MobileBaguer ya tiene un módulo PCC (Tracking, Rutero, Cierres OP), pero las pantallas del menú ShowRoom de legacy se están migrando al módulo Producto.
**Decisión:** PCC Corte y PCC Op por Cerrar se registran como submódulos de Producto, con códigos `PCC_XXX` (`PCC_COR` para el primero).
**Consecuencias:** el menú ShowRoom queda junto en Producto, que es donde también irá «En espera». Se dejan pantallas con «PCC» fuera del módulo PCC, y eso debe quedar claro para quien las busque. Aplica a SR-001 y SR-002.
**Revisa a:** —

### ADR-003 · 2026-11-10 · Cierres OP se queda en el módulo PCC con `OP_CRR`
**Contexto:** Cierres OP sale del menú ShowRoom de legacy (`CIOP`), igual que las pantallas que ADR-002 llevó a Producto. Pero ya existe en MobileBaguer dentro del módulo PCC, con el código `OP_CRR` asignado a usuarios. SR-003 lo rediseña.
**Decisión:** Cierres OP sigue en PCC con `OP_CRR`. ADR-002 aplica solo a las pantallas de ShowRoom que no existían en Flutter.
**Consecuencias:** no hay altas ni reasignaciones de permisos, y quien lo usa lo encuentra donde siempre. El menú ShowRoom de legacy queda repartido entre Producto (PCC Corte, PCC Op por Cerrar) y PCC (Cierres OP). Por eso las dos pantallas hermanas comparten diseño pero viven en módulos distintos.
**Revisa a:** ADR-002
