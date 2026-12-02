# Auditoría AQ-017 — Paz y salvo: el cliente pide el certificado de cada comercio desde la app

> Auditor: Claude Code / Opus 5.5 · Fecha: 2026-12-01
> Implementó: Claude Code / Opus 5.5 (T1–T5 y los ajustes del 2026-11-30 y 2026-12-01; los ajustes, en esta misma sesión) · HEAD: `0c23a6e`
> **Sesgo declarado:** la sesión que audita implementó los ajustes recientes. Los revisores R1–R4 y R7 corrieron en subagentes con contexto limpio; este consolidador verificó cada hallazgo en el código antes de clasificarlo. Se recomienda una auditoría adicional en sesión nueva u otro modelo.
> Panel: R1 funcional y R2 bugs (motor `code-review`: eje de estándares y eje de spec), R3 calidad (diff de 6.509 líneas y módulos compartidos), R4 defensivo (escrituras de estado y auth), R6 fidelidad de interfaz (hay mockup), R7 seguridad (texto libre del usuario, tokens y Bearer) · Contraste: `spec.md` + `plan.md` (con sus notas fechadas) + `docs/mockups/AQ-017-certificados-paz-y-salvo.html` + contrato «Documentacion servicio registrar PQR.md» · Fidelidad de interfaz: **NO VERIFICADA → /qa**
> Base auditada:
> - `worktrees/AQ-017/quac/app-quac-v2` (`feature/AQ-017-certificados` vs `develop` en `be2e418`; 21 commits, 40 archivos)

> **Actualización 2026-12-01 (pedida por la arquitecta en la misma sesión):** se corrigieron dos P2 recomendados.
> - «Volver» y el back del sistema tras «Recibimos tu solicitud» van a la lista de comercios. Tiene test de regresión para los dos caminos y la suite de certificados queda en 165 en verde.
> - La documentación (README del feature, iteración, `AGENTS.md`, spec §4/§6/D7/§9) quedó actualizada.
>
> El P2 del 2xx mal formado sigue abierto.

## Veredicto: APPROVED

La rama hace lo que piden la spec y el plan vigente:
- Lista de comercios, detalle y solicitud del certificado.
- Bloque del paz y salvo de POR CUOTAS.
- «Antes de cancelar tu cupo» con «Continuar» y «Conservar mi cupo».
- Preguntas de la cancelación y PQR por `POST /v2/pqr`. La arquitecta confirmó el 2026-12-01 que funciona contra pruebas.

No hay P0 ni P1. Quedan diez P2 y once P3. Se recomiendan tres P2 para corregir ahora: dos pueden duplicar la PQR y uno es documentación desactualizada.

La parte visual (R6) no la verificó el auditor y pasa a `/qa` con la lista de pantallas de abajo. T4, el aviso POR CUOTAS según el dato de backend, sigue abierta tal como registra el plan; el bloque se muestra según el nombre del comercio por un desvío aprobado el 2026-11-30.

## Hallazgos

### P2 — Tras «Recibimos tu solicitud», «Volver» permite radicar una segunda PQR (recomendado corregir ahora)

**Archivos:**
- `lib/features/certificados/presentation/screens/preguntas_cancelacion_screen.dart:62-93`
- `lib/features/certificados/domain/cancelacion_cupo.dart:150` (provider `autoDispose`)
- Mockup de la guía, vista `pqr`: el «Volver» va al inicio.

**Qué pasa:** con la PQR registrada, `QuacBackButton` y el back del sistema hacen `maybePop` y regresan a «Antes de cancelar tu cupo». El estado de radicación se descarta (autoDispose). Si el cliente toca «Continuar» y luego «Enviar solicitud» otra vez, sale una segunda PQR. Disparador: el back del sistema en la pantalla de éxito.

**Impacto real:** una PQR duplicada en el CRM. La mitigan el límite de 5 por hora del servicio y que un asesor contacta al cliente. Se puede recuperar.

**Fix esperado:** en `RadicacionRegistrada`, que el back haga lo mismo que «Entendido»: `context.go(Routes.masCertificados)`, usando `PopScope(canPop: false)` y redirigiendo.

---

### P2 — Un 2xx que no se puede leer se muestra como «no pudimos registrar» e invita a repetir (recomendado corregir ahora)

**Archivos:**
- `lib/features/certificados/data/pqr_api.dart:50-51`
- `lib/features/certificados/data/certificados_dtos.dart:225-233`
- `ResultadoSolicitudCertificado.fromJson` (`certificados_dtos.dart:133`)

**Qué pasa:** si `/v2/pqr` responde 200 sin `n_ticket`, o con `uuid` que no es texto, el `TypeError` se convierte en el genérico «No pudimos registrar…», aunque la PQR sí quedó. Lo mismo pasa con `POST …/Solicitar`, que muestra «Reintentar». Lo dispara una respuesta 200 con forma distinta a la del contrato; el CRM ya cambió de contrato dos veces en este REQ (T5 y `nitEmpresa`).

**Impacto real:** el cliente repite y queda una solicitud duplicada.

**Fix esperado:** un 2xx con formato inesperado se trata como éxito sin número (la confirmación ya existe), o con un texto neutro que no diga «no se registró». Además, aceptar un `uuid` que no sea texto.

---

### P2 — Documentación del repo y de la spec desactualizada (recomendado corregir ahora)

**Archivos:**
- `lib/features/certificados/README.md:24` dice «Pendiente: Task 4 bloqueado», con 3 servicios y 2 rutas. Hoy hay 6 servicios y 4 rutas.
- `docs/iteraciones/aq-017-certificados.md` no menciona «Antes de cancelar», las preguntas ni la PQR.
- `AGENTS.md:101` (Trampas) dice que el logging solo oculta `Authorization` y `TokenAPP`; ya oculta también `TokenCrmBaguer`.
- `AGENTS.md:94` no menciona `TOKEN_CRM_BAGUER` en `env.json`.
- `spec.md` §4 «Excluido», D7 y §9 siguen excluyendo la cancelación, la PQR y `PreguntasCancelacion`. El plan las trae de vuelta en notas fechadas.

**Impacto real:** el siguiente que toque el feature, o `/qa`, parte de un mapa equivocado. `AGENTS.md` exige que la documentación acompañe al cambio.

**Fix esperado:** actualizar README, iteración y `AGENTS.md` del repo. Que la arquitecta pase a la spec los cambios de alcance del 2026-11-30 y el 2026-12-01 (D7 y §4).

---

### P2 — El reintento de `RetryInterceptor` puede salir con el Bearer de otra sesión

**Archivos:**
- `lib/features/certificados/data/certificados_dio.dart:63-66`

**Qué pasa:** en `POST …/Solicitar` con `connectionTimeout`, el reintento (backoff de hasta unos 90 s) vuelve a leer el token del storage. Si en ese intervalo el cliente A cierra sesión y B inicia, el POST sale con el Bearer de B. La generación descarta la respuesta, pero la solicitud ya salió. Hacen falta un timeout de conexión y un cambio de usuario en menos de 90 s.

**Impacto real:** un certificado pedido a nombre de B, que le llega a su propio correo. Es muy poco frecuente. En `AuthTokenInterceptor` el mismo patrón es PREEXISTENTE.

**Fix:** fijar el Bearer en `options.extra` en el primer intento, o marcar `solicitar` como sin reintento.

---

### P2 — `pqr_api.dart` no usa `mensajeErrorRed` ni los textos comunes

**Archivos:**
- `lib/features/certificados/data/pqr_api.dart:20-66`
- `AGENTS.md` §Convenciones: «errores sin escenario → `mensajeErrorRed(e)`»

**Qué pasa:** redefine `generico` y `limite`, que ya existen en `mensaje_error_red.dart` (`kMensajeErrorGenerico`, `kMensajeDemasiadasSolicitudes`). Además, `_mensajeDe` duplica `_textoDelCuerpo` de `certificados_api.dart:150`.

**Fix:** reutilizar las constantes comunes y una sola función de extracción del mensaje.

---

### P2 — Calidad y alcance (sin efecto para el cliente)

- `lib/shared/widgets/quac_tarjeta_resultado.dart`: agrega `neutro`, `extra`, `expandir` y `colorNota`, que solo usa certificados. No tiene test propio del widget compartido.
- Encabezado eyebrow + título con `TextStyle` literal repetido en las cuatro pantallas del feature. Es la costumbre del módulo; AGENTS pide fuentes desde `core/theme/`.
- Campos que no se usan: `ComercioCertificado.codigo`, `RegistroPqr.uuid` y `PreguntaCancelacion.tipo`.
- 14 de 21 commits sin tipo convencional (`AQ-017: …` en vez de `feat(AQ-017): …`, AGENTS §9).
- El commit `a834e3b` agrega el `AGENTS.md` completo del repo dentro de esta rama. Está aprobado en el corte del 2026-11-27, pero conviene que el PR lo diga.

## P3 — anexo

1. La `descripcion` total no se limita a 10.000. Hoy son 3 preguntas: unos 6.000 como máximo.
2. El NIT no se valida con `^\d{5,15}$` antes de enviarlo; el servicio respondería 422.
3. El 422 muestra `error.message` del servidor tal cual.
4. Un timeout de recepción en `/v2/pqr` (la PQR pudo quedar) se muestra como el genérico, con el botón activo.
5. La ruta `/mas/certificados/1/paz-y-salvo/preguntas` radica una PQR «de POR CUOTAS» hacia el NIT de BAGUER. Solo se llega con navegación interna; no hay deep links nativos.
6. El cuerpo de un 400/409 se muestra sin tope de longitud.
7. No hay test que compruebe que el 401 de `/v2/pqr` cierra la sesión con el `dioProvider` real.
8. `_Adaptador` y `_SinRed` están copiados en 3 archivos de test.
9. `cancelacion_cupo_api_test.dart` prueba `/v2/pqr`; su nombre es engañoso.
10. No hay test directo de `textoCedidaATuAval` ni de `notaLineaAtencion`.
11. Falta «Máximo tres preguntas. Nos ayudan a mejorar.» de la guía `AQ-017-presentacion.html`. El mockup aprobado no define esa pantalla.

## Verificaciones ejecutadas

- Revisión estática en subagentes:
  - Estándares contra `AGENTS.md` del repo, el GLOSSARY y la base de smells.
  - Fidelidad contra spec, plan, mockup y contrato PQR.
  - Defensivo y seguridad: doble envío, reintentos, 401, frontera de sesión, secretos en `git log -p`, redactado del logging, IDOR.
- El consolidador revisó en el código:
  - el back de la pantalla de éxito (`preguntas_cancelacion_screen.dart:62-93`);
  - el `TypeError` → genérico (`pqr_api.dart:50`);
  - el mapeo de estados de `pqr_api.dart:55-66`.
- Comandos re-ejecutados por el consolidador:
  - `fvm dart format --output=none --set-exit-if-changed lib test` → 0 cambios.
  - `fvm flutter analyze lib test` → No issues found.
  - `fvm flutter test` (suite completa) → 1.732 en verde y 5 fallos, todos en `test/core/icono_app/icono_app_service_test.dart`. Los causa el cambio **local sin commit** `if (kDebugMode) return;` en `icono_app_service.dart`. Con el archivo comprometido, `test/core/icono_app` pasa completo (59/59). El cambio local se restauró después.
- Servicio real: la arquitecta reporta el 2026-12-01 que `/v2/pqr` ya registra la PQR en pruebas, después del ajuste de backend. El auditor no lo reprodujo (no tiene sesión).
- BD: no aplica (sin SQL).

## Resultado de pruebas

- Código comprometido: la suite completa queda en verde (1.737). Las 5 rojas son del cambio local del ícono, que no entra a la rama.
- Analyze y format, limpios.

## Limitaciones de verificación

- **R6 no verificado por el auditor** (no levantó el emulador con capturas). Pasa a `/qa`. Cada pantalla se compara contra el mockup y la guía a 390 px:
  1. Lista de comercios: sin «TUS COMERCIOS», tarjetas separadas con flecha.
  2. Detalle con pie fijo y botón.
  3. Confirmación a pantalla completa: nota corta oscura, bloque «¿Necesitas el paz y salvo?» bajo la nota en POR CUOTAS, «Entendido» al final.
  4. Aviso del 400/409 y falla con la línea de atención en texto oscuro.
  5. «Antes de cancelar tu cupo» con «Continuar» y «Conservar mi cupo» → «Conservas tu cupo».
  6. Preguntas: botón desactivado hasta responder las obligatorias, «Radicando solicitud», back bloqueado en vuelo.
  7. «Recibimos tu solicitud» con el ticket.
  8. Errores de la PQR: 429, 422 y 502.
- `origin/develop` no se pudo actualizar (el fetch falla por credenciales). La base auditada es la última conocida, `be2e418`.
- La rama **no está en GitHub**: 17 commits locales sin push. El workspace tiene 24.

## Riesgos residuales

1. PQR duplicada por el back tras el éxito o por un 2xx mal formado (los dos P2 recomendados).
2. T4 sigue según el nombre del comercio, no según el dato de backend (spec §8 punto 7).
3. ~~`TokenCrmBaguer` queda compilado en el APK.~~ Resuelto el 2026-12-02: se retiraron el header y la variable `TOKEN_CRM_BAGUER`.
4. Con `/v2/pqr`, la PQR se radica sin las validaciones de `CancelacionCupo` (cupo activo, sin saldo, sin cesión a TUAVAL). Es una decisión de la arquitecta del 2026-12-01; falta confirmarla con backend.
