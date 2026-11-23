# SR-003 · Brainstorming — PCC: rediseñar Cierres OP (OP_CRR) con el lenguaje de PCC Op por Cerrar y paridad con legacy

> **Fecha:** 2026-11-10 · **Tamaño:** acotado (la arquitecta: «solo quiero cambiar el diseño») · **Nace de:** `dev` (roadmap)
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> «ahora necesito que migres el modulo de Cierres OP de la app de legacy a la app de baguer manteniendo la arquitectura de back de Clean Architecture + CQRS + MediatR + Dapper y en la app de fluter de clean arquitecture de domain data y presentation, sin generar archivos de barril.» — Laura Lopez, `/roadmap SR-003`, 2026-11-10.
>
> Precisión en la entrevista del roadmap: «el modulo OP_CRR esta implementado pero no me gusta el diseño y el filtro de la fecha de hasta esta mal implemnetado porque me debe dejar consultar fechas futuras, genera una idea de diseño para hacer el cambio del módulo de OP_CRR». Brechas con legacy: «como este en legacy». Bloque SR-003 de `../../roadmap.md`, ADR-003.

## 2. Terreno verificado

Mapa completo: `docs/contexto/CIOP.md` (subagente, lectura de código y `git fetch`, 2026-11-10).

- **Linaje:** MobileBaguer `origin/dev` = `f6cfa120` y no contiene SR-002. En `cierresOP/`, SR-002 solo cambia `pages/cierre_op_page.dart` (+2 −269, cambia el bottom sheet privado por el compartido). El compartido `producto/shared/widgets/searchable_bottom_sheet.dart` no existe en `dev`. ConnectionAPI `origin/dev` = `d677c2ca` ya contiene SR-002.
- **Pantalla Flutter hoy** (`lib/presentation/modules/pcc/cierresOP/`, page de 1133 líneas y card de 1007):
  - Filtros: Marca, Género, Prenda, Desde, Hasta y Auditado (TODAS/Si/No). Los cinco son obligatorios y no hay «Todas» en Marca, Género ni Prenda (page:826-839).
  - Fechas: por defecto hoy − 30 → hoy. Los dos selectores tienen `lastDate: DateTime.now()` (page:58-60, 767-771). No se valida desde ≤ hasta.
- **Tarjeta Flutter:** código, nombre recortado, marca, #OP, margen con colores, Cerradas / Programadas / Cumplimiento %, costo, presupuesto (si > 0), precio, fecha dd/MM/yy, proyecto y atraso (si > 0). Liquidación solo sale si es > 0. Muestras no se pinta.
  - **Auditado:** pide confirmación y deja el botón deshabilitado como «Auditado». No vuelve a consultar.
  - **NotiTarea:** abre un diálogo y crea la tarea en Taskmania a hoy + 3 días.
  - **Permisos:** fijos en `true`.
- **Legacy (`CIOP`):** las fechas arrancan en hoy–hoy y el selector no tiene fecha máxima. Valida desde ≤ hasta. La vista Razor pinta Costo OP, Presu OP y Precio (`$#,###`), Margen %, la foto, Program, Cerradas, Unid. Liquidación, Muestras, Días atraso, Fecha, Marca y NombreRef.
- **Brechas que D8 deja fuera:** COP1/COP2 sin aplicar (existen `PermissionHelper` y `POST usuario/validarPermiso`). El parámetro de NotiTarea se pide por una ruta que no coincide con la de la API (`Utils/parametro/{n}` contra `?nombreParametro=`). Falta la validación desde ≤ hasta.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | Qué datos lleva la tarjeta rediseñada | resuelta en D9 |
| 2 | Hasta qué fecha futura deja escoger «Hasta» | resuelta en D10 |
| 3 | Si el diseño agrega «Todas» a los filtros, que hoy son obligatorios | resuelta en D11 |
| 4 | Si `APP_SRCierresOPRevision` alterna o solo marca | descartada por D8 (la acción no cambia) |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Cierres OP se queda en el módulo PCC con `OP_CRR` | ADR-003 | 2026-11-10 |
| D2 | `feature/SR-003` nace de `dev`, fuera del tren SR-001 → SR-002 | Decisión de la arquitecta en el roadmap | 2026-11-10 |
| D3 | Sin archivos barril: no se crean y se borra `cierre_op_exports.dart` | Roadmap | 2026-11-10 |
| D4 | El diseño sigue el lenguaje de PCC Op por Cerrar: filtros plegables, icono de filtros en el AppBar, «N OP encontradas» compacto y tarjetas con acciones | Roadmap; pantallas hermanas | 2026-11-10 |
| D5 | «Hasta» acepta fechas futuras | Pedido de la arquitecta | 2026-11-10 |
| D6 | Las brechas funcionales se cierran como en legacy: NotiTarea, permisos `COP1`/`COP2` y «La fecha inicial no debe ser menor» | «como este en legacy» | 2026-11-10 |
| D7 | Auditar y NotiTarea pasan por domain/data y bloc; ConnectionAPI se toca solo si el front lo exige | Roadmap | 2026-11-10 |
| D8 | SR-003 es REQ nuevo, acotado: solo el diseño nuevo de la pantalla y «Hasta» con fechas futuras. Revisa D6 y D7: los permisos `COP1`/`COP2`, el arreglo de NotiTarea, la validación desde ≤ hasta y el paso de las acciones a capas quedan fuera, como deuda en el roadmap. Las acciones conservan su lógica actual. Sin cambios en ConnectionAPI | «solo quiero cambiar el diseño», ronda 1 | 2026-11-10 |
| D9 | La tarjeta lleva los mismos datos de hoy, reorganizados con la jerarquía de la tarjeta de PCC Op por Cerrar. No se agrega Muestras | Cambio solo visual (D8) | 2026-11-10 |
| D10 | «Hasta» deja escoger hasta hoy + 1 año (el 10/11/2026 llega al 10/11/2027). «Desde» sigue hasta hoy | Fechas futuras sin un calendario interminable | 2026-11-10 |
| D11 | Marca, Género y Prenda arrancan en «Todas», como en legacy. Con «Todas», el cliente manda el literal `**TODAS**` (los parámetros son obligatorios en `GET api/produccion/cierres-op` y pasan crudos al SP), sin cambios en ConnectionAPI. Auditado sigue en TODAS/Si/No como hoy | «como este en legacy y que funcione en flutter» | 2026-11-10 |
| D12 | Tarjeta: variante A del mockup (foto ancha con el margen encima, costos destacados, métricas en fila, chips y franja de acciones) | Aprobada por la arquitecta | 2026-11-10 |
| D13 | Textos como PCC Op por Cerrar: título «Cierres OP», «Fecha inicial» y «Fecha final», «N OP encontradas» y texto de ayuda antes de consultar. Se quita el aviso «Por favor completa todos los filtros», que con «Todas» ya no puede salir. No se agrega «Actualizar» y el error sigue como hoy («Volver a intentar») | Licencias del mockup aprobadas y rechazadas por la arquitecta | 2026-11-10 |
| D14 | El mockup `docs/mockups/SR-003-cierres-op.html` es el contrato visual | Aprobado con D12 y D13 | 2026-11-10 |
| D15 | Revisa D9. La tarjeta lleva los campos de legacy: foto, Costo OP, Presu OP, Precio, Margen %, Programadas, Cerradas, Unid. Liquidación, Muestras, Días atraso, Fecha cierre, Marca y Nombre ref. Todos se muestran siempre, como en la tabla de legacy. Días atraso incluye los negativos y el 0, porque el API manda negativos. Proyecto y #OP van debajo del nombre de la referencia en letra pequeña. Se quitan Cumplimiento % y Código | Pedido de la arquitecta durante la implementación: «la idea es que los campos del legacy aparezcan en la de flutter» | 2026-11-10 |
| D16 | Revisa D12 en la foto. Va vertical (3:4) a la izquierda, completa y sin recorte, con los datos a la derecha. Las fotos son verticales y la franja ancha las recortaba. El resto de la jerarquía de la variante A se mantiene | Pedido de la arquitecta: «parte de la imagen se pierda y eso no debe ser así» | 2026-11-10 |
| D17 | Revisa D8 en permisos. Los permisos `COP1` (filtro Auditado y botón Auditar) y `COP2` (botón Notitarea) se leen del token de sesión. Se busca el submódulo `OP_CRR` en cualquier módulo del usuario de la sesión, como `requisiciones_page.dart`, porque el código del módulo padre viene de la BD y no está en ningún repo. Ajustado en la implementación el 2026-11-10. Sin el permiso, el control no se muestra, como en legacy. Sin cambios en ConnectionAPI | Pedido de la arquitecta: «los cuales va a agarrar desde el token como el resto de módulos» | 2026-11-10 |
| D18 | Revisa D8 en Notitarea. El parámetro `UsuarioAsignaTareaCierreOP` se pide por la ruta que expone el API (`GET api/Utils/parametro?nombreParametro=`) y se toma su `valor`. Si viene vacío, se usa `DIRPRODUC1`, como en legacy. El resto del flujo de Notitarea no cambia | Pedido de la arquitecta: «arregla Notitarea» | 2026-11-10 |
