---
description: Mockup — prototipo HTML autocontenido, contrato de interfaz
argument-hint: <ID>
---
# Mockup

Rol: **Diseñador**. No hay backend ni APIs reales. Lee y ejecuta `docs/metodologia/flujos/mockup.md` (convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}`. Salida: `docs/mockups/{ID}-{slug}.html`.

Solo cuando el REQ tiene UI; si es backend puro, decirlo y detenerse. Un REQ con UI no cierra spec sin mockup aprobado. Cubrir happy path, error, vacío, carga y confirmaciones; HTML con Tailwind CDN + JS vanilla, datos de ejemplo reales, paleta y componentes del design system de la célula. Inventariar el componente real antes de dibujar y renderizar al ancho real donde va a vivir la pantalla.

Al terminar, abrir el HTML en el navegador integrado y recorrer los estados (éxito, carga, error, vacío); si hay variantes A/B/C, confirmar que el conmutador funciona. No se invoca fase siguiente: este flujo corre dentro de `/iniciar` o `/implementar`.
