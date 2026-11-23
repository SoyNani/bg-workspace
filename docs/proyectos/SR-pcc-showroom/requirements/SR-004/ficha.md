# Ficha de Requerimiento: SR-004

**Título:** Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter
**Fecha:** 2026-11-10
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

«En espera» lista las referencias congeladas o en Zona Franca, con su stock y los días de traslado a tienda. Hoy solo existe en la app legacy. La consulta pasa al módulo Producto de MobileBaguer, con la misma información que legacy:

- Filtros: Marca, Género y Tipo de espera.
- Tarjetas con foto, Stock y Stock tienda.
- Con «Congelado», solo las referencias que el WMS tiene como congeladas.

La pantalla sigue el diseño de PCC Op por Cerrar, con filtros que se pliegan al consultar. Es solo de consulta.

## Tarjeta principal en el tracker

**Título:** SR-004 — Producto: migrar la consulta En espera (PCC_ESP) de la app legacy a Flutter
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Consulta En espera de punta a punta

**Descripción:** Quien tiene `PCC_ESP` ve «En espera» en Producto. Al entrar, la pantalla no consulta. Con Género y Tipo de espera escogidos en filtros básicos, «Consultar» trae del API las referencias en espera y las lista con Referencia y Nombre. El API responde 400 si falta género o tipo, o si el tipo no es válido.

**Checklist:**
- [ ] [B] Task 1: Endpoint `GET api/producto/en-espera` y submódulo `PCC_ESP` con una lista mínima (también [F])

**Resp.:** Full-stack:

---

### Subtarea 2: Paridad de Congelados

**Descripción:** Con «Congelado», el endpoint deja solo las referencias de `APP_SREnEspera` que también trae `SBERP_WMSCongelados`, como en legacy. El conteo de la app coincide con el de legacy. Con «Zona Franca», el resultado no cambia.

**Checklist:**
- [ ] [B] Task 2: Cruce con Congelados en ConnectionAPI

**Resp.:** Back:

---

### Subtarea 3: Pantalla según el mockup

**Descripción:** La pantalla «En espera» queda como el mockup:

- Marca y Género se escogen en hojas con buscador; Marca arranca en «Todas» y Género no ofrece «Todas».
- Tipo de espera es un desplegable en línea.
- Si falta un filtro, aparecen los avisos de legacy y el campo se marca en rojo.
- Al consultar, los filtros se pliegan, el icono de filtros aparece en la barra superior y se lee «N referencias encontradas».
- Hay estados de carga, vacío y error con «Reintentar».

**Checklist:**
- [ ] [F] Task 3: Pantalla completa según el mockup

**Resp.:** Front:

---

### Subtarea 4: Tarjeta de referencia

**Descripción:** Cada referencia se ve en la tarjeta del mockup:

- Foto vertical completa a la izquierda, con un marcador si no hay foto, y en grande al tocarla.
- Referencia, Marca y Nombre.
- Stock tal como llega.
- «Stock tienda» con «N días» (o «1 día»), solo cuando `stockTienda` es «Si».

**Checklist:**
- [ ] [F] Task 4: Tarjeta de referencia en espera

**Resp.:** Front:

---

### Subtarea 5 (siempre la última): Validación QA

**Descripción:** Verificar que todos los flujos funcionan después de la integración.

**Documento:** el contenido de `docs/proyectos/SR-pcc-showroom/requirements/SR-004/qa.md` (lo genera `/qa SR-004`).
