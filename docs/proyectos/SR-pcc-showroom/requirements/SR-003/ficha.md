# Ficha de Requerimiento: SR-003

**Título:** Cierres OP: nuevo diseño de la pantalla y fecha final con fechas futuras
**Fecha:** 2026-11-10
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

La pantalla Cierres OP (módulo PCC) tiene hoy un diseño distinto al de su pantalla hermana PCC Op por Cerrar. Además, no deja escoger una fecha final futura y obliga a elegir marca, género y prenda. El cambio la redibuja con el mismo lenguaje que PCC Op por Cerrar:

- Filtros que se pliegan tras consultar, con un icono de filtros arriba.
- El conteo de OP en una línea pequeña.
- Una tarjeta nueva, con la foto ancha y los costos destacados.

Además, «Fecha final» deja escoger hasta un año adelante y Marca, Género y Prenda arrancan en «Todas», como en la app legacy. Los datos, las acciones Auditar y Notitarea y la consulta siguen como hoy.

## Tarjeta principal en el tracker

**Título:** SR-003 — Cierres OP: nuevo diseño de la pantalla y fecha final con fechas futuras
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Pantalla organizada en piezas, sin cambio visual

**Descripción:** La pantalla Cierres OP se ve y funciona exactamente igual que hoy, pero la página y la tarjeta quedan partidas en widgets de un archivo cada uno: filtros, selector con búsqueda, vistas de error y vacío, diálogo de confirmación de auditado y diálogo de Notitarea. Se borra el archivo barril del módulo.

**Checklist:**
- [ ] [F] Task 1: Cierres OP en widgets pequeños, sin cambio visual

**Resp.:** Front:

---

### Subtarea 2: Página rediseñada

**Descripción:** La pantalla se titula «Cierres OP». Arranca con los filtros abiertos, Marca, Género, Tipo de prenda y Auditado en «Todas», y un texto de ayuda, sin consultar. «Fecha final» deja escoger hasta hoy + 1 año. Al consultar, los filtros se pliegan, aparece un icono de filtros en la barra superior y debajo se lee «N OP encontradas». La carga, el vacío y el error siguen el mockup, con «Volver a intentar» como hoy.

**Checklist:**
- [ ] [F] Task 2: Página rediseñada: filtros, fechas, «Todas», plegado y estados

**Resp.:** Front:

---

### Subtarea 3: Tarjeta nueva

**Descripción:** Cada OP se ve en la tarjeta de la variante A del mockup. Lleva la foto ancha con el margen encima, los costos destacados en formato «$ 18.450.000», Cerradas, Programadas y Cumplimiento en fila, y chips de #OP, fecha, proyecto, atraso y liquidación (estos dos solo si son > 0). La franja de acciones tiene «Auditar» y «Notitarea», que funcionan como hoy. Los datos son los mismos que muestra la tarjeta actual.

**Checklist:**
- [ ] [F] Task 3: Tarjeta variante A

**Resp.:** Front:

---

### Subtarea 4 (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración.

**Documento:** el contenido de `docs/proyectos/SR-pcc-showroom/requirements/SR-003/qa.md` (lo genera `/qa SR-003`).
