# RU-001 · Brainstorming — Rutero de producción: {pendiente título}

> **Fecha:** 2026-11-12 · **Tamaño:** {pendiente} · **Nace de:** `{pendiente}`
> Registro de la entrevista. La spec lo referencia; no lo repite.

## 1. Idea verbatim

> en la app de flutter ya se tiene migrado en modulo de rutero produccion sin embargo hay cosas que aun hacen falta y que deben quedar exactamente como en la app legacy, el back de la app legacy debe migrarse a la api de connectionDev en una rama,1.  cuando en el sistema hay 2 pasos abiertos, dado que existen procesos alternos como fusionado, sesgo, estampado, bordado. Al avanzar un paso no inicia el consecutivo por lo que ya tenemos uno abierto, en la app no está funcionando igual.

Fuente: arquitecto, `/iniciar`, 2026-11-12.

## 2. Terreno verificado

- «Avanzar paso» no es del Rutero de producción (`RUTP`) sino del **Tracking de producción** (`PRTR`, permiso `TRAV`); ver `docs/contexto/PCC.md` §4.
- Legacy: `ProduccionTrackingViewModel.Avanzar()` → `Produccion/TrackingFlujoAvanzar` (ApiBaguer) → SP `APP_PCCTrackingAvanzar(Usuario, NumeroOP, IdProceso, CantidadCerrar, AvanzarPermiso)`; el mensaje lo devuelve el SP en JSON. Envía `IdProceso = DatosFlujo[último].IdProceso`.
- Flutter: botón «Avanzar Proceso» por cada proceso iniciado y no cerrado → `POST produccion/tracking/avanzar` en ConnectionAPI → `AvanzarProcesoHandler` → **el mismo SP** `APP_PCCTrackingAvanzar`; `AvanzarPermiso` se resuelve en servidor con `TRAV`. No llama al API legacy.
- ConnectionAPI ya tiene el endpoint de avanzar; no falta endpoint del legacy para este flujo.
- La regla «si ya hay un paso abierto no se inicia el consecutivo» no está en C# ni en Dart: vive dentro del SP (texto no versionado, POR CONFIRMAR).
- Paso abierto = `FechaInicio` con valor y `FechaCierre` vacía (`ProduccionTrackingFlujoModel.cs:46-52`). ConnectionAPI `ObtenerPasoActualYSiguienteAsync` ya contempla varios pasos abiertos en paralelo para mostrar.
- Linaje: ninguna rama `feature/*` sin desplegar toca tracking ni rutero en MobileBaguer ni ConnectionAPI.

## 3. Incógnitas

| # | Pregunta | Estado |
|---|---|---|
| 1 | ¿Qué hace `APP_PCCTrackingAvanzar` con dos pasos abiertos y cuál dato enviado (cantidad, `AvanzarPermiso`, usuario) cambia su decisión? | abierta: el arquitecto pega el texto del SP |
| 2 | Diferencias secundarias halladas: cantidad siempre editable en Flutter (legacy solo en pasos de `pasostracking`), paso 176 habilitado, botón del modal sin chequear `TRAV`, respuesta Icono 0 mostrada como «Error:» | abierta: ¿entran en RU-001? |

## 4. Decisiones

| # | Decisión | Por qué | Fecha |
|---|---|---|---|
| D1 | RU-001 cubre solo la regla de dos pasos abiertos al avanzar; otros faltantes del rutero van en REQ aparte | Alcance acotado | 2026-11-12 |
| D2 | Solo se migra a ConnectionAPI un endpoint legacy si el flujo lo necesita y no existe; si existe, no se toca | Respuesta del arquitecto | 2026-11-12 |
| D3 | El REQ es del Tracking de producción (se abre desde el Rutero de producción); el título lo nombra Tracking | El avanzar vive en Tracking (`TRAV`) | 2026-11-12 |
| D4 | Acotado, REQ nuevo, nace de `dev` en MobileBaguer y ConnectionAPI | Flujo existente; ninguna rama sin desplegar toca Tracking | 2026-11-12 |
