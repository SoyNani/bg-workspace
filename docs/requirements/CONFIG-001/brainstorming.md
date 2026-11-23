# CONFIG-001 · Brainstorming — Perfil: pedir el permiso de ubicación al iniciar la app y mostrar la latitud y la longitud en Configuración

> **Fecha:** 2026-11-19 · **Tamaño:** acotado · **Nace de:** `dev`
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> actualmente en la app de legacy en la seccion de Informacion, se puede ver la latitud y la longitud del dispositivo actual... esa informacion se usa en rutero produccion y mas adelante en el comercial, viual y otros, la idea es que en la app de flutter la app pida el permiso de ubicacion y en el perfil del usaurio donde esta la paret de Configuracion se muestre la latutud y la longitud crea una rama en connectionAPI y no subas push de commits

Fuente: Laura Lopez (arquitecta), `/iniciar`, 2026-11-19.

## 2. Terreno verificado

- **Legacy, Información:** `InformacionAppPage.xaml:19-27` muestra versión, usuario, latitud y longitud. Lee la ubicación una vez al abrir (`InformacionAppViewModel.cs:29`) con `Helper.GetUbicacion` (Plugin.Geolocator, precisión 500 m, timeout 3 s). El permiso se pide al usarla; si se niega o no llega, los campos quedan vacíos.
- **Legacy, rutero producción:** valida en el cliente que el usuario esté a menos de 400 m de la bodega (`RuteroProduccionViewModel.cs:430-456`). Cada módulo lee la ubicación por su cuenta, no la toma de Información. Comercial, visual, ecommerce, encuesta y otros ya la usan.
- **Flutter `origin/dev`, perfil:** `profile.dart` → `SettingsSection` (`settings_section.dart:33`) con «Iniciar con biometría», «Notificaciones» y «Verificar actualizaciones». Notificaciones relee el permiso al volver a la app (`profile.dart:43-81`): es el patrón a seguir.
- **Flutter, ubicación:** ya están `geolocator ^13.0.2` y `permission_handler ^12.0.1`. `RuteroHelper.getUbicacion` (`rutero_helper.dart:42-146`) ya maneja GPS apagado, permiso, denegado para siempre y timeout de 5 s. Rutero producción la pide al usarla.
- **Flutter, permisos de plataforma:** Android declara FINE y COARSE. **iOS `Info.plist` no tiene `NSLocationWhenInUseUsageDescription`**: sin esa clave iOS no muestra el diálogo de ubicación.
- **Flutter, cuándo se piden permisos hoy:** notificaciones al arrancar (`app_initializer.dart:136`); cámara y ubicación al usarlas.
- **ConnectionAPI:** no hay endpoint que reciba la ubicación del usuario o del dispositivo. Mostrarla en el perfil no requiere back. Rama `feature/CONFIG-001` creada local desde `origin/dev` (695264e), sin upstream ni push, por orden de la arquitecta.
- **Glosario:** `docs/contexto/GLOSSARY.md` no define ubicación, perfil ni configuración.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | Nace de `dev`. | No hay REQ vivo que toque perfil o ubicación. | 2026-11-19 |
| D2 | Acotado: pedir el permiso y mostrar latitud y longitud en Perfil > Configuración. Usarla en rutero, comercial o visual va en otros REQ. | Dos resultados nuevos sobre una pantalla existente. | 2026-11-19 |
| D3 | Rama local `feature/CONFIG-001` en ConnectionAPI desde `origin/dev`, sin push. Tampoco se hace push del commit de `docs/`. | Orden de la arquitecta. | 2026-11-19 |
| D4 | La app pide el permiso de ubicación al arrancar, como notificaciones (en cada arranque, D9). | Rutero, comercial y visual lo encuentran ya concedido. | 2026-11-19 |
| D5 | Perfil > Configuración muestra solo latitud y longitud con 6 decimales, leídas una vez al abrir el perfil, sin precisión ni refresco. | Igual que la página Información del legacy. | 2026-11-19 |
| D6 | Sin permiso, con GPS apagado o sin lectura a tiempo, los campos quedan vacíos, sin mensaje. | Igual que el legacy. | 2026-11-19 |
| D7 | Solo toca `flutter/MobileBaguer`. La ubicación se lee del GPS del teléfono con la lectura que ya existe en la app; no hay servicio nuevo. La rama de ConnectionAPI queda vacía. | Mostrar no requiere back; guardar la ubicación en el servidor queda para otro REQ. | 2026-11-19 |
| D8 | Solo en la variante Baguer empresa; FactuYa (vendedor) no cambia. | Rutero, comercial y visual son de la app empresa. | 2026-11-19 |
| D9 | El permiso se pide en cada arranque mientras no esté concedido. | Orden de la arquitecta: «siempre se pide al iniciar la app». | 2026-11-19 |
| D11 | Igual que notificaciones: en cada arranque se pide el permiso. Si el sistema ya lo bloqueó (Android tras dos negativas, iOS tras la primera), la petición no muestra nada y no hay aviso propio. | La arquitecta pidió el mismo comportamiento de notificaciones; el bloqueo es del sistema operativo. | 2026-11-19 |
| D10 | Texto de iOS: «Baguer usa tu ubicación para validar tus visitas en el rutero y mostrarte tus coordenadas en el perfil.» | Explica el uso real. | 2026-11-19 |
| D12 | Dos filas nuevas después de «Notificaciones»: «Latitud» (icono `swap_vert`) y «Longitud» (icono `swap_horiz`), con el valor a la derecha. Mockup `docs/mockups/CONFIG-001-ubicacion-perfil.html` aprobado. | Propuesta A, como los dos campos del legacy; iconos distintos a pedido de la arquitecta. | 2026-11-19 |
| D13 | Mientras se lee el GPS (hasta 5 s), cada fila muestra el indicador giratorio de «Verificar actualizaciones». | Aprobado en el mockup. | 2026-11-19 |
| D14 | Revisa a D7 solo para el perfil: el perfil lee la ubicación con precisión media (wifi o red) y tope de 5 s, sin la lectura de rutero. Rutero no cambia. | En prueba real las filas salían vacías: la lectura de rutero pide primero GPS satelital por 5 s y el tope del perfil cortaba antes de pasar a wifi o red; el legacy usa precisión de 500 m. | 2026-11-19 |
