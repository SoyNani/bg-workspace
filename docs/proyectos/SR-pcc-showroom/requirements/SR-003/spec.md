# SR-003: Cierres OP: nuevo diseño de la pantalla y fecha final con fechas futuras

> **Repos:** `flutter/MobileBaguer` · **Autor:** Laura Lopez · **Fecha:** 2026-11-10 · **Estado:** aprobada
> **Nace de:** `dev` · **Rama:** `feature/SR-003` · **Roadmap:** `docs/proyectos/SR-pcc-showroom/roadmap.md`
> Justificación de cada decisión: [`brainstorming.md`](brainstorming.md). Esta spec no la repite. Mapa del módulo: `docs/contexto/CIOP.md`.

## 1. Resumen

Cierres OP, del módulo PCC de MobileBaguer, ya consulta las OP cerradas y deja marcarlas como auditadas o crear una tarea de auditoría. Pero su diseño no sigue el de su pantalla hermana PCC Op por Cerrar. El calendario de «Hasta» no deja pasar de hoy, así que no se pueden consultar fechas futuras. Además obliga a escoger Marca, Género y Prenda: no hay «Todas», que sí tenía legacy. Para buscar en todas las marcas hay que consultar marca por marca.

La pantalla se redibuja con el lenguaje de PCC Op por Cerrar. Tiene filtros que se pliegan tras consultar, un icono de filtros en la barra superior, el conteo en una línea pequeña y tarjetas con la jerarquía de PCC Op por Cerrar. «Fecha final» deja escoger hasta un año adelante. Marca, Género y Prenda arrancan en «Todas», como en legacy. El cambio es de diseño y no toca ConnectionAPI. Los datos, las acciones y la lógica de consulta siguen como hoy, salvo «Todas».

## 2. Resultado esperado

- [ ] La pantalla se titula «Cierres OP» y, antes de consultar, muestra los filtros abiertos y un texto de ayuda.
- [ ] Los filtros son «Fecha inicial», «Fecha final», «Marca», «Género», «Tipo de prenda» (con búsqueda) y «Auditado» (Todas, Sí, No), con el botón «Consultar». Marca, Género y Tipo de prenda arrancan en «Todas».
- [ ] El calendario de «Fecha final» deja escoger hasta hoy + 1 año. El de «Fecha inicial», hasta hoy.
- [ ] Al consultar, los filtros se pliegan. En la barra superior aparece un icono de filtros que los abre y los cierra, y debajo una línea pequeña con «N OP encontradas».
- [ ] Cada OP se ve en una tarjeta con los campos de legacy: foto vertical completa a la izquierda, Costo OP, Presu OP, Precio, Margen %, Programadas, Cerradas, Unid. Liquidación, Muestras, Días atraso (también negativos), Fecha cierre, Marca y Nombre ref. Debajo del nombre, en letra pequeña, van Proyecto y #OP. Abajo, una franja con «Auditar» y «Notitarea» (D15, D16).
- [ ] «Auditar» y «Notitarea» funcionan como hoy (confirmación, diálogo y tarea), con el nuevo aspecto.
- [ ] El filtro «Auditado» y el botón «Auditar» solo se ven con el permiso `COP1`, y «Notitarea» solo con `COP2`. Los permisos se leen del token, como en el resto de módulos (D17).
- [ ] «Notitarea» crea la tarea asignada al usuario del parámetro `UsuarioAsignaTareaCierreOP`, o a `DIRPRODUC1` si viene vacío (D18).
- [ ] Se ven los estados de carga, vacío y error. El de error mantiene «Volver a intentar» y el comportamiento actual.

## 3. Criterios de aceptación

1. Dado un usuario con `OP_CRR`, cuando abre PCC → «Cierres OP» el 10/11/2026, entonces ve los filtros abiertos con Fecha inicial 11/10/2026, Fecha final 10/11/2026, Marca, Género y Tipo de prenda en «Todas» y Auditado en «Todas», y no se hace ninguna consulta.
2. Dado el calendario de «Fecha final» abierto el 10/11/2026, entonces deja escoger el 10/11/2027 y no el 11/11/2027. El de «Fecha inicial» no deja escoger el 11/11/2026.
3. Dado todo en «Todas», cuando se toca «Consultar», entonces la llamada envía `**TODAS**` en marca, género y tipo de prenda, y el resultado coincide con el de legacy para el mismo rango y Auditado.
4. Dado «Marca» = Baguer, cuando se consulta, entonces se envía `Baguer` en marca y `**TODAS**` en lo demás.
5. Dada una consulta que trae 14 OP, entonces los filtros quedan plegados, se lee «14 OP encontradas» y el icono de filtros los vuelve a abrir con los valores usados.
6. Dada una OP con CostoCierre 18450000, entonces la tarjeta muestra «$ 18.450.000». Una OP sin foto muestra un marcador. Una foto vertical se ve completa, sin recorte. Una OP con DiasAtraso −5 muestra «−5». Se ven Muestras y Unid. Liquidación aunque valgan 0, y no se ven Cumplimiento ni Código (D15, D16).
7. Dada una OP sin auditar, cuando se toca «Auditar» y se confirma, entonces queda «Auditado» deshabilitado, como hoy.
8. Dado «Notitarea», cuando se completa el diálogo, entonces se crea la tarea igual que hoy.
9. Dado que el servidor devuelve una lista vacía, entonces se ve el estado vacío. Dado un error, entonces se ve el mensaje con «Volver a intentar», que hace lo mismo que hoy.
10. El aviso «Por favor completa todos los filtros» ya no aparece.
11. Dado un usuario con `OP_CRR` sin `COP1`, entonces no ve el filtro «Auditado» ni el botón «Auditar». Con `COP1`, los ve. Sin `COP2`, no ve «Notitarea»; con `COP2`, lo ve.
12. Dado «Notitarea» con un detalle, cuando se confirma, entonces la app pide `GET api/Utils/parametro?nombreParametro=UsuarioAsignaTareaCierreOP` y crea la tarea asignada a su `valor`. Si `valor` viene vacío, la asigna a `DIRPRODUC1`. Muestra el aviso de éxito o de error.

## 4. Alcance

**Incluido:**
- Rediseño de la página, la tarjeta y los estados de Cierres OP según el mockup.
- «Fecha final» con fechas futuras.
- «Todas» en Marca, Género y Tipo de prenda.
- Borrar el archivo barril de Cierres OP.

**Excluido:**
- Validar los permisos en el servidor: solo se leen del token (D17).

- Validar que la fecha inicial no pase de la final (D8, deuda).
- Mover Auditar y Notitarea a usecase, repositorio y bloc (D8, deuda).
- Cambios en ConnectionAPI (D8).
- Validar o recalcular Días atraso: se muestra tal como llega (D15).
- El botón «Actualizar» (D13).
- Cambiar la pantalla de lugar (D1, ADR-003).

## 5. Decisiones

| # | Decisión | Qué implica para el código |
|---|---|---|
| D1 | Cierres OP sigue en PCC con `OP_CRR` (ADR-003) | Sin cambios de ruta, menú ni permisos |
| D2 | `feature/SR-003` nace de `dev`, fuera del tren | Worktree desde `origin/dev` de MobileBaguer; no hay selector compartido de SR-002 |
| D3 | Sin archivos barril: no se crean y se borra el de Cierres OP | Imports directos |
| D4 | Lenguaje visual de PCC Op por Cerrar | Filtros plegables, icono en el AppBar, conteo compacto |
| D5 | «Hasta» acepta fechas futuras | Fecha máxima del calendario de la fecha final |
| D6 | Brechas cerradas como en legacy (revisada por D8) | — |
| D7 | Acciones a capas, back solo si hace falta (revisada por D8) | — |
| D8 | Solo diseño y «Hasta»; sin ConnectionAPI; las acciones conservan su lógica | Cambio en la capa de presentación; domain y data sin tocar salvo lo que exija D11 |
| D9 | La tarjeta lleva los mismos datos de hoy, reorganizados | Mismo modelo; cambia el widget |
| D10 | «Fecha final» hasta hoy + 1 año; «Fecha inicial» hasta hoy | Dos fechas máximas distintas |
| D11 | Marca, Género y Prenda arrancan en «Todas»; el cliente manda `**TODAS**` | Opción fija «Todas» en los selectores y traducción al literal antes de llamar |
| D12 | Tarjeta: variante A del mockup | Jerarquía de la tarjeta de PCC Op por Cerrar |
| D13 | Textos como PCC Op por Cerrar; se quita «completa todos los filtros»; sin «Actualizar»; el error sigue como hoy | Textos y estados según el mockup |
| D14 | El mockup `docs/mockups/SR-003-cierres-op.html` es el contrato visual | Página, tarjeta, filtros y estados según el mockup |
| D15 | Revisa D9: la tarjeta lleva los campos de legacy, siempre visibles, con Días atraso negativo; Proyecto y #OP en letra pequeña bajo el nombre; sin Cumplimiento ni Código | El widget de la tarjeta; la entidad ya trae Muestras |
| D16 | Revisa D12 en la foto: va vertical 3:4 a la izquierda, completa | Prevalece sobre el mockup en la tarjeta |
| D17 | `COP1`/`COP2` desde el token: `OP_CRR` buscado en cualquier módulo del usuario de la sesión (como `requisiciones_page.dart`) | Presentación; sin ConnectionAPI; OPS-SR-003-1 |
| D18 | Notitarea pide el parámetro con `?nombreParametro=`, lee `valor` y usa `DIRPRODUC1` como respaldo | Servicio de acciones de cierre OP |

## 6. Contratos

| Qué | Repo | Cambio |
|---|---|---|
| `GET api/produccion/cierres-op?desde&hasta&marca&genero&tipoPrenda&auditado` | `flutter/ConnectionAPI` | Sin cambio. Con «Todas», el cliente envía `**TODAS**` en marca, genero y tipoPrenda (son obligatorios y pasan crudos al SP `APP_SRCierresOP`) |
| `POST api/produccion/marcar-auditado`, parámetro de Notitarea y Taskmania | `flutter/ConnectionAPI` | Sin cambio; el cliente los llama como hoy |
| Pantalla «Cierres OP» (`OP_CRR`) | `flutter/MobileBaguer` | Modificada: diseño, fechas y «Todas» |

## 7. Despliegue

**Linaje:** `feature/SR-003` nace de `dev` en MobileBaguer (D2). Va por fuera del tren SR-001 → SR-002.
**SQL / DDL:** sin SQL.
**Pre-requisitos operativos:** OPS-SR-003-1. Antes del deploy, la arquitecta confirma que los permisos `COP1` y `COP2` existen bajo el submódulo `OP_CRR` en el catálogo de permisos de MobileBaguer y que están asignados a quienes hoy auditan y crean Notitareas. Sin eso, nadie verá esos controles (D17).
**Orden de deploy entre repos:** solo MobileBaguer.

## 8. Dependencias y deuda

- **Depende de:** nada.
- **Toca lo mismo que:**
  - SR-002, que cambia la página de Cierres OP para usar el selector con búsqueda compartido y no está en `dev`. El que se integre segundo resuelve el conflicto en esa página.
  - Si SR-002 entra primero, SR-003 puede adoptar el selector compartido al rebasar.
- **Deuda documentada** (D8, va al roadmap):
  - No se valida que la fecha inicial no pase de la final.
  - Las acciones se llaman desde la tarjeta, sin usecase.
  - El cliente conoce el literal `**TODAS**` del SP (D11).
  - No hay pruebas automáticas del módulo.

## 9. Estado

| Ítem | Estado |
|---|---|
| Spec | aprobada, 2026-11-10 |
| Plan | |
| Implementación | |
| Auditoría | |
| PR / deploy | |

## 10. Cambios posteriores

| REQ hijo | Fecha | Bullet de §2 afectado |
|---|---|---|
