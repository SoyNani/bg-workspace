# Flujo `/mockup` — contrato de interfaz (HTML)

Rol: **diseñador**. No hay backend ni APIs reales.

Leer antes: [`_convenciones.md`](_convenciones.md).

## Cuándo

El REQ tiene UI (pantalla nueva, cambio de layout, flujo visual). Si es backend puro: decirlo y detenerse.

Gate: un REQ con UI **no cierra spec** sin mockup aprobado (`/iniciar` paso 5).

## Pasos

1. Leer spec o brainstorming del ID.
2. Cubrir happy path, error, vacío, carga, confirmaciones.
3. Un HTML autocontenido: Tailwind CDN + JS vanilla. Paleta y componentes del design system de la célula. Datos de ejemplo reales (no lorem). Si hay varias pantallas: navegación lateral o pestañas, y cada pantalla con el título del flujo que representa.
4. Guardar en `docs/mockups/{ID}-{slug}.html`.
5. Listar flujos cubiertos y los que quedaron fuera.

## Reglas de fidelidad (aplican a cualquier modelo)

- **Inventariar el control desplegado antes de dibujar:** abrir el componente real que hoy tiene la pantalla; nunca sustituir una utilidad existente por un control genérico.
- **Dibujar desde el render real, al ancho real:** si el mockup reutiliza un componente existente (tarjetas, pestañas, tablas), copiar cómo se ve **renderizado al ancho donde va a vivir** (un modal de 1400 px no es la página de 1440 px), no solo sus clases. Si el render real no cabe o no se parece a lo que se quiere, el mockup lo dice explícitamente («cambia el layout de X») y eso entra al plan como tarea.
- **Tipografía y estética contra el CSS compilado** (o el render), nunca solo contra el fuente.
- **Chrome completo y tarjetas rellenas** con datos reales de ejemplo; estados de éxito, carga y falla.
- **Solo cambia lo pedido.** Lo que el REQ no toca (filtros, encabezado, tarjetas vecinas) se calca del componente real en `origin/{principal}`, nunca con recuadros «sin cambios» ni con controles redibujados de memoria.
- **Variantes conmutables A/B/C** en el mismo HTML cuando hay una decisión de layout abierta o el arquitecto pide rediseñar: mostrar vale más que describir. «Otra propuesta» cambia el concepto, no solo la paleta: una variante de color no cuenta como propuesta distinta.
- **«Mejorar el aspecto» no es rediseñar.** Ante un pedido difuso («que se vea menos gris»), proponer primero 1 o 2 acentos sobre la pantalla actual (un color de fondo, una etiqueta con más contraste), sin cambiar la jerarquía. Si un cambio no gusta, revertir solo ese cambio y dejar lo demás.
- **Textos del mockup en palabras simples.** Sin metáforas ni frases rebuscadas, y sin códigos internos de contratos o pasos, ni siquiera con leyenda: el servicio se describe por lo que hace («un servicio evalúa el escenario del cliente»).
- Si hay varios mockups en `docs/mockups/` para el mismo REQ, antes de implementar el arquitecto dice cuál manda.

El mockup aprobado es la fuente de verdad visual. La spec define datos y componentes, no el diseño final.
