# Requerimiento para backend: bloquear una segunda solicitud de cancelación de cupo desde la app

> AQ-017 · 2026-12-03 · De: app-quac-v2 · Para: backend api-quac-v2 / CRM Baguer

## 1. Problema

Desde la app, un cliente de POR CUOTAS puede pedir el paz y salvo con cancelación de cupo así:

1. «Antes de cancelar tu cupo» (`GET …/CertificadosCartera/{empresa}/AntesDeCancelar`).
2. «Cuéntanos por qué» (`GET …/CertificadosCartera/PreguntasCancelacion`).
3. Se radica una PQR (`POST /v2/pqr`).

Hoy nada impide que el cliente repita el flujo y radique otra PQR por el mismo motivo mientras la primera sigue en trámite. El único freno es el límite de 5 PQR por hora de `/v2/pqr`.

**Lo que se necesita:** si el cliente ya tiene una solicitud de cancelación de cupo hecha desde la app, no debe poder crear otra. Cuando lo intente, la app le muestra el mensaje que devuelva el servicio, con el número y la fecha de la solicitud que ya tiene.

## 2. Reparto de responsabilidades

| Qué | Quién |
|---|---|
| Saber si el cliente ya tiene una solicitud de cancelación vigente | **Backend** |
| Reglas del bloqueo: cuánto dura y qué estados de la PQR cuentan como vigentes | **Backend** |
| Cómo se identifica que una PQR es de cancelación de cupo desde la app | **Backend** (ver §5) |
| Texto del mensaje para el cliente | **Backend** (la app lo muestra tal cual) |
| Mostrar el bloqueo y no dejar avanzar | **App** |

La app no decide nada del bloqueo. Solo lee el estado que devuelve el servicio.

## 3. Dónde va la validación

Va en **dos puntos**:

| # | Servicio | Para qué |
|---|---|---|
| V1 | `GET /v2/crmbaguer/CertificadosCartera/{empresa}/AntesDeCancelar` | **Entrada del flujo.** Si ya hay una solicitud, la app muestra el mensaje en lugar de la advertencia. El cliente no llega a las preguntas. |
| V2 | `POST /v2/pqr` | **Red de seguridad.** Rechaza la PQR duplicada aunque llegue por otro camino: doble toque, una versión vieja de la app, dos teléfonos con la misma cuenta, o una solicitud creada entre V1 y el envío. |

Las dos validaciones aplican la **misma regla**.

## 4. Contratos que necesita la app

### 4.1 `GET …/{empresa}/AntesDeCancelar`: nuevo campo `solicitudVigente`

**Sin solicitud vigente** (igual que hoy, más el campo en `null`):

```json
{
  "status": "success",
  "data": {
    "titulo": "Antes de cancelar tu cupo",
    "descripcion": "Para darte el paz y salvo de Por Cuotas cancelaremos tu cupo de $1.500.000.",
    "items": ["Tu cupo quedará en $0 …", "…"],
    "solicitudVigente": null
  }
}
```

**Con solicitud vigente:**

```json
{
  "status": "success",
  "data": {
    "titulo": "Ya tienes una solicitud en trámite",
    "descripcion": null,
    "items": [],
    "solicitudVigente": {
      "numero": "123456",
      "fecha": "2026-12-01T10:15:00-05:00",
      "estado": "en_tramite",
      "mensaje": "Ya radicaste una solicitud de cancelación de cupo. Un asesor de servicio al cliente te contactará para confirmarla."
    }
  }
}
```

| Campo | Tipo | Obligatorio | Uso en la app |
|---|---|---|---|
| `solicitudVigente` | objeto o `null` | Sí (puede ser `null`) | Si no es `null`, la app muestra el bloqueo y oculta «Continuar». Si el campo no llega, la app sigue como hoy. |
| `solicitudVigente.mensaje` | string | Sí | Texto principal, tal cual. |
| `solicitudVigente.numero` | string | Sí | Número de la PQR existente, el mismo `n_ticket` que devolvió `/v2/pqr`. |
| `solicitudVigente.fecha` | string ISO 8601 con zona | Sí | Fecha de radicación. La app la formatea («1 de diciembre de 2026»). |
| `solicitudVigente.estado` | string | No | Para soporte y log. La app no decide con él. |
| `titulo` | string | Sí | Título de la pantalla en los dos casos. |

Se responde **200**, porque no es un error sino un estado. Lo demás sigue igual: 400 con texto, 401 y 502.

### 4.2 `POST /v2/pqr`: nuevo rechazo 409

Cuando ya existe una solicitud vigente, la PQR **no se registra** y responde:

```json
HTTP 409
{
  "escenario": 803,
  "titulo": "Ya tienes una solicitud en trámite",
  "mensaje": "Ya radicaste una solicitud de cancelación de cupo. Un asesor de servicio al cliente te contactará para confirmarla.",
  "ayuda": "¿Necesitas ayuda? Llámanos al 607 700 0225.",
  "data": {
    "numero": "123456",
    "fecha": "2026-12-01T10:15:00-05:00"
  }
}
```

- El escenario `803` es una propuesta. Usen el siguiente número libre de su catálogo y avísennos cuál queda.
- `mensaje` es obligatorio. `data.numero` y `data.fecha` se piden para mostrar lo mismo que en V1.
- El 409 no cuenta para el límite de 5 PQR por hora (429).

## 5. Cómo identificar la PQR (lo decide backend)

Hoy `POST /v2/pqr` recibe solo `nit_comercio` y `descripcion` libre, y no guarda tabla propia: solo `log_api`. Con eso no se puede saber con seguridad que una PQR es de cancelación de cupo. Opciones para que backend evalúe:

| Opción | Cómo | Nota |
|---|---|---|
| A | La app envía un campo nuevo, p. ej. `"motivo": "cancelacion_cupo"`. Backend guarda cada PQR con motivo, cliente, comercio, `n_ticket`, fecha y estado, y consulta ahí. | Si eligen esta, la app agrega el campo. Avísennos el nombre y el valor. |
| B | Volver a registrar la cancelación en el CRM (`CancelacionCupo`), que ya llena `cancelacionPendiente` en `GET /{empresa}` y aparece en `Solicitudes`. | Cambia la decisión del 2026-12-01 de usar `/v2/pqr`; requiere acordarlo con la arquitecta. |
| C | Inferirlo: PQR desde la app hacia el NIT de POR CUOTAS = cancelación. | Frágil: cualquier otra PQR futura a POR CUOTAS bloquearía. |

Hay que definir también **qué estados de la PQR cuentan como vigentes**: por ejemplo, abierta o en trámite sí; cerrada sin cancelar no. Ese estado debe consultarse en el sistema destino (QUAC o CRM Baguer), donde se gestiona el ticket.

## 6. Qué hará la app con esto

- **V1, con `solicitudVigente`:** pantalla con `titulo`, `mensaje`, «Número de solicitud: {numero}», «Radicada el {fecha}» y el botón «Entendido», que lleva a la lista de comercios. No muestra «Continuar» ni «Conservar mi cupo».
- **V2, el 409:** en la pantalla de preguntas, el mismo contenido en lugar del formulario, con «Entendido» que lleva a la lista de comercios.
- **Si el campo no llega** (backend aún sin desplegar): el flujo sigue como hoy.

## 7. Criterios de aceptación (para probar juntos en pruebas)

1. Cliente sin solicitudes: `AntesDeCancelar` trae `solicitudVigente: null` y la PQR se radica.
2. El mismo cliente, justo después: `AntesDeCancelar` trae `solicitudVigente` con el número y la fecha de la PQR del paso 1.
3. Con una solicitud vigente, `POST /v2/pqr` responde 409 con `mensaje`, `numero` y `fecha`, y **no** crea una PQR nueva.
4. Con la solicitud ya no vigente según la regla de backend (p. ej. cerrada): `solicitudVigente` vuelve a `null` y se permite radicar.
5. Otra PQR que no sea de cancelación (si existe) no bloquea ni queda bloqueada.
6. El bloqueo es por cliente, el del Bearer: otro cliente no se ve afectado.

## 8. Preguntas para backend

1. ¿Qué opción de §5 eligen? Si es A, nombre y valor del campo.
2. ¿Qué estados de la PQR cuentan como vigentes y dónde se consulta el estado?
3. Número de escenario del 409.
4. Texto final de `titulo` y `mensaje`. Si quieren, nosotros proponemos uno.
5. Fecha estimada de despliegue en pruebas.
