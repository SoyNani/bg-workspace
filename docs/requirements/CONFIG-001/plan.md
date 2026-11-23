# Plan · CONFIG-001 · Perfil: pedir el permiso de ubicación al iniciar la app y mostrar la latitud y la longitud en Configuración

> **Spec:** [`spec.md`](./spec.md) · **Mockup:** `docs/mockups/CONFIG-001-ubicacion-perfil.html` · **Aprobado:** 2026-11-19
> **Linaje:** `feature/CONFIG-001` nace de `dev` por repo: `flutter/MobileBaguer` → `origin/dev`. `flutter/ConnectionAPI` → rama local vacía, sin tasks (spec D3, D7). Tren: —.
> **Repos:** `flutter/MobileBaguer` · **Depende de:** ninguna
> **Reparto:** una persona

## Restricciones

- Sin push de ramas ni de commits mientras la arquitecta no lo pida (spec D3).
- La variante vendedor (FactuYa) no cambia: ni petición al arrancar ni filas en el perfil (D8).
- Rutero producción y los demás usos de `RuteroHelper.getUbicacion` y `GpsService` no cambian de comportamiento (criterio 10): no se modifica su firma ni su valor por defecto.
- El perfil nunca pide el permiso, nunca muestra diálogos ni toasts por la ubicación y no relee al volver a la app (D5, D6).
- Sin back, sin SQL, sin endpoint (D7). Excluido de la spec §4: precisión en metros, refresco, aviso propio con el permiso bloqueado, segundo plano.
- Código y comentarios en español; Clean Architecture; tema oscuro con `AppColors` (`repos/flutter/MobileBaguer/AGENTS.md`).

## Resultados esperados → Tasks

| Bullet de spec §2 (literal) | Tasks |
|---|---|
| «Al iniciar la app Baguer empresa, si el permiso de ubicación no está concedido, el sistema muestra su diálogo de permiso; en iOS, con el texto «Baguer usa tu ubicación para validar tus visitas en el rutero y mostrarte tus coordenadas en el perfil.».» | T1 |
| «En Perfil > Configuración, entre «Notificaciones» y «Verificar actualizaciones», aparecen las filas «Latitud» y «Longitud», con su valor a la derecha y 6 decimales.» | T2 |
| «Mientras se lee el GPS, cada fila muestra el indicador giratorio de «Verificar actualizaciones».» | T2 |
| «Sin permiso, con el GPS apagado o sin lectura a tiempo, las filas quedan sin valor y sin mensaje.» | T2 |

*Cero gaps, cero scope creep: cada bullet tiene task y cada task tiene bullet.*

## Orden

| Bloque | Tasks | Se puede paralelizar | Verificación del bloque |
|---|---|---|---|
| 1 | T1, T2 | T1 ∥ T2 | `flutter test` en verde. En un Android real: arranque empresa → diálogo de ubicación tras el de notificaciones; perfil → filas con valores. En el arranque vendedor no hay diálogo de ubicación |

---

### Task 1: Permiso de ubicación al arrancar
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** opus · permisos del sistema en el arranque, con casos borde (bloqueado, excepción, variante)
**Qué entrega:** Al iniciar la app Baguer empresa, si el permiso de ubicación no está concedido, el sistema muestra su diálogo de permiso después del de notificaciones, en cada arranque. En iOS el diálogo muestra el texto acordado. La app FactuYa no pide ubicación al arrancar y el arranque nunca se rompe por la ubicación.
**Files:**
- Create: `lib/core/services/permiso_ubicacion_service.dart` — servicio que consulta y, si hace falta, pide el permiso de ubicación; recibe por constructor las funciones de consulta y petición del sistema (por defecto las de `geolocator`) para poder probarlo.
- Modify: `lib/core/init/app_initializer.dart` — en `initialize`, después de `_initializeFirebase()` y antes de quitar el splash, pide el permiso solo si `flavor == AppFlavor.empresa`.
- Modify: `lib/core/di/service_locator.dart` (ruta real según `setup()`) — registro del servicio.
- Modify: `ios/Runner/Info.plist` — clave `NSLocationWhenInUseUsageDescription` con el texto de spec D10.
- Create: `test/core/services/permiso_ubicacion_service_test.dart` — pruebas del servicio.
**Contrato:**
- Regla: si el estado actual es «mientras se usa» o «siempre», no pide nada. En cualquier otro estado (sin decidir, negado o negado para siempre), llama la petición del sistema; si el sistema la bloqueó, no aparece nada (D9, D11). No muestra diálogos propios ni abre los ajustes.
- La petición se espera (`await`) en serie después de la de notificaciones, para que nunca haya dos diálogos de permiso a la vez. Cualquier excepción se atrapa y se registra; el arranque sigue (criterio 1). Va en su propio `try`, fuera del de Firebase, para que un fallo de Firebase no la salte.
- No pide ubicación en segundo plano. Android ya declara FINE y COARSE: el manifiesto no cambia.
- Texto de iOS literal: «Baguer usa tu ubicación para validar tus visitas en el rutero y mostrarte tus coordenadas en el perfil.»
**Costura de prueba:** `test/core/services/permiso_ubicacion_service_test.dart`, con funciones falsas del sistema: (a) concedido → no pide; (b) sin decidir → pide una vez; (c) negado → pide; (d) negado para siempre → llama la petición y no lanza; (e) la consulta lanza excepción → no propaga. La condición de variante se verifica a mano (`FlavorConfig` ignora inicializaciones repetidas en un mismo proceso de test).
**Verificación:** `flutter test test/core/services/permiso_ubicacion_service_test.dart` en verde. Manual: `flutter run --flavor empresa -t lib/main.dart` con el permiso revocado → diálogo de ubicación tras el de notificaciones; negar y reabrir → aparece otra vez; `flutter run --flavor vendedor -t lib/main_vendedor.dart` → sin diálogo de ubicación. En iOS (si hay equipo), el diálogo muestra el texto de D10.
- [ ] Hecha · evidencia: código en `6f156842`; `flutter test test/core/services/permiso_ubicacion_service_test.dart` 7/7 en verde y `flutter analyze` sin hallazgos (corridos por la sesión). **Pendiente:** verificación manual en Android (empresa y vendedor) e iPhone. Revisión: sin P0/P1; P2 anotados: doble `try` (servicio y arranque), cuarto sitio que pide el permiso (`GpsService`, `RuteroHelper`), nombres `_consultar`/`_pedir`.

### Task 2: Latitud y Longitud en Perfil > Configuración
**Repo:** `flutter/MobileBaguer`
**Bloqueada por:** ninguna
**Ejecutor:** sonnet · pantalla
**Qué entrega:** Al abrir el perfil en la app Baguer empresa, Configuración muestra las filas «Latitud» y «Longitud» entre «Notificaciones» y «Verificar actualizaciones», con el valor del GPS a la derecha y 6 decimales. Mientras lee, cada fila muestra el indicador giratorio, hasta 5 segundos. Sin permiso, con el GPS apagado o sin lectura a tiempo, las filas quedan vacías y sin mensaje.
**Files:**
- Create: `lib/presentation/core/pages/profile/services/lector_ubicacion_perfil.dart` (o la carpeta que el repo use para utilidades del perfil) — lee la ubicación una vez: si el permiso no está concedido devuelve vacío sin pedirlo; si está concedido, lee con precisión media (wifi o red) con un tope total de 5 s, sin `RuteroHelper` (D14); cualquier error o tiempo agotado → vacío. Recibe por constructor la consulta del permiso y la lectura, para probarlo.
- Modify: `lib/presentation/core/pages/profile/pages/profile.dart` — estado local en `_ProfileView` (como `_permisoNotificaciones`): «cargando» y la ubicación leída; lectura una sola vez en `initState`, solo si `FlavorConfig.instance.flavor == AppFlavor.empresa`. No se relee en `resumed`.
- Modify: `lib/presentation/core/pages/profile/widgets/settings_section.dart` — parámetros nuevos opcionales para mostrar las filas, sus valores y el estado de carga; las filas usan `_buildSettingsItem`, iconos `Icons.swap_vert` (Latitud) y `Icons.swap_horiz` (Longitud), valor a la derecha y el mismo indicador giratorio de «Verificar actualizaciones».
- Create: `test/presentation/core/pages/profile/settings_section_test.dart` y `test/presentation/core/pages/profile/lector_ubicacion_perfil_test.dart`.
**Contrato:**
- Formato: `toStringAsFixed(6)` con punto decimal. Ej.: `4.609710` y `-74.081750`.
- Filas ocultas cuando el parámetro de mostrar está apagado (variante vendedor). Ningún toast, diálogo ni petición de permiso desde el perfil (D6, D11).
- No se cambian `ProfileBloc` ni la firma de `RuteroHelper.getUbicacion`.
- Visual: igual al mockup aprobado (`docs/mockups/CONFIG-001-ubicacion-perfil.html`).
**Costura de prueba:**
- `settings_section_test.dart` (widget): con valores → «Latitud» `4.609710` y «Longitud» `-74.081750`, en orden después de «Notificaciones» y antes de «Verificar actualizaciones»; cargando → dos indicadores giratorios; sin valor → filas sin texto de valor; mostrar apagado → no existen las filas.
- `lector_ubicacion_perfil_test.dart`: permiso negado → vacío y la lectura no se llama; concedido → devuelve la ubicación; la lectura tarda más de 5 s → vacío; la lectura lanza → vacío.
**Verificación:** `flutter test test/presentation/core/pages/profile/` en verde. Manual en Android con el flavor empresa: con el permiso concedido, el perfil muestra las coordenadas del teléfono; con el GPS apagado, filas vacías sin mensaje; con el permiso revocado, abrir el perfil no muestra diálogo y las filas quedan vacías. Flavor vendedor: sin filas.
- [ ] Hecha · evidencia: código en `83ed2d6e`; `flutter test test/presentation/core/pages/profile/` 14/14 en verde y `flutter analyze` sin hallazgos (corridos por la sesión); suite completa 331/331. **Pendiente:** verificación manual en Android (empresa: valores, GPS apagado, permiso revocado sin diálogo; vendedor: sin filas) y captura frente al mockup a 390 px (R6). Revisión: sin P0/P1; P2 anotados: carpeta `profile/services/` fuera de la estructura de AGENTS.md, lector instanciado sin GetIt, 5 s repetido y spinner duplicado, el tope no cancela la lectura de fondo, sin test de `ProfilePage` completa (variante y una sola lectura), spinner 24 px vs 20 px del mockup (el plan pide el mismo indicador).

---

## Tasks OPS

| # | Qué | Quién | Antes o después del deploy |
|---|---|---|---|
| — | Sin tareas operativas: no hay SQL ni configuración de servidor. Es una versión nueva de la app (en iOS, el texto del permiso solo llega con la nueva compilación). | — | — |

## Riesgos residuales

- La espera del permiso de ubicación alarga el splash del primer arranque hasta que el usuario responda, igual que hoy con notificaciones.
- En iOS no hay equipo verificado en el workspace: si no se prueba en iPhone, el criterio 4 queda verificado solo por la clave declarada.
- `repos/flutter/MobileBaguer/AGENTS.md` dice que `test/` casi no existe, pero en `origin/dev` hay muchas pruebas: el ejecutor lo corrige en «Trampas» si lo confirma.
- No se comparó el perfil con las ramas personales sin fusionar (`Edwin-dev`, `Farit-dev`, `Mafe-dev`, `Santiago-dev`), porque no tienen base común con `dev` (spec §8).
