# Ficha de Requerimiento: CONFIG-001

**Título:** Perfil: pedir el permiso de ubicación al iniciar la app y mostrar la latitud y la longitud en Configuración
**Fecha:** 2026-11-19
**Solicitado por:** Laura Lopez
**Estado:** Pendiente

## Descripción del Requisito

En la app legacy, la página Información muestra la latitud y la longitud del teléfono, que el usuario usa para comprobar el GPS antes de rutero producción. La app Flutter no tiene dónde verlas y en iOS no puede pedir el permiso. La app Baguer empresa pide el permiso de ubicación en cada arranque, igual que notificaciones, y Perfil > Configuración muestra «Latitud» y «Longitud». Sin cambios en el servidor.

## Tarjeta principal en el tracker

**Título:** CONFIG-001 — Perfil: pedir el permiso de ubicación al iniciar la app y mostrar la latitud y la longitud en Configuración
**Descripción:** Copiar contenido de `spec.md`

## Subtareas

### Subtarea 1: Pedir permiso de ubicación al abrir la app

**Descripción:** Al iniciar la app Baguer empresa, si el permiso de ubicación no está concedido, el sistema muestra su diálogo de permiso después del de notificaciones, en cada arranque. En iOS el diálogo muestra el texto acordado. La app FactuYa no pide ubicación al arrancar y el arranque nunca se rompe por la ubicación.

**Checklist:**
- [ ] [F] Task 1: Permiso de ubicación al arrancar

**Resp.:** Front:

---

### Subtarea 2: Ver latitud y longitud en el perfil

**Descripción:** Al abrir el perfil en la app Baguer empresa, Configuración muestra las filas «Latitud» y «Longitud» entre «Notificaciones» y «Verificar actualizaciones», con el valor del GPS a la derecha y 6 decimales. Mientras lee, cada fila muestra el indicador giratorio, hasta 5 segundos. Sin permiso, con el GPS apagado o sin lectura a tiempo, las filas quedan vacías y sin mensaje.

**Checklist:**
- [ ] [F] Task 2: Latitud y Longitud en Perfil > Configuración

**Resp.:** Front:

---

### Subtarea 3 (siempre la última): Validación QA

**Descripción:** Verificar en Android (y en iPhone si hay equipo) el permiso al arrancar en las dos variantes, las filas del perfil con permiso, sin permiso y con el GPS apagado, y que rutero producción sigue validando la distancia igual que hoy.

**Documento:** el contenido de `docs/requirements/CONFIG-001/qa.md` (lo genera `/qa CONFIG-001`).
