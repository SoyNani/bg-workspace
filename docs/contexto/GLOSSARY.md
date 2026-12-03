# GLOSSARY · ecosistema

> Glosario y decisiones que condicionan a más de un REQ. Se crea con la primera entrada, no antes. Las entradas no se editan: se agregan nuevas que revisan a las viejas.

## Glosario

| Término | Significa | No confundir con |
|---|---|---|
| Soporte de permiso | Archivo (foto o PDF) que respalda un permiso de nómina, por ejemplo la constancia de una cita médica. Un permiso puede tener varios; cada uno es una línea con fecha y usuario. | Motivo del permiso |
| Soporte posterior | Soporte que el jefe inmediato adjunta después de creado el permiso. Solo se puede adjuntar a los permisos que el sistema marca con soporte posterior pendiente; la app no calcula la regla. (UP-001) | Soporte que el empleado adjunta al crear la solicitud |
| Jefe inmediato | En la app Flutter, el usuario con el submódulo `PERMISO` de Gestión de permisos. Aprueba los permisos de su equipo y adjunta soportes posteriores. (UP-001) | Usuario con `PERM_NOM` (Nómina), que entra a la misma pantalla sin estas opciones |
| Log de inactivación | Registro de un contrato que el sistema pasó a inactivo, con la fecha de inactivación, el jefe y el estado de gestión. Se consulta por rango de fechas y solo lo ve quien tiene el submódulo `ACT_LOG` de Activación de contratos. (AC-001) | Historial de activaciones: las gestiones que hizo RR. HH. sobre contratos inactivos |
| Log de inactivación (revisa la entrada anterior) | Igual que la anterior, pero lo ve quien tiene el permiso `ACT_LOG` del submódulo `ACT_CON` (módulo `RH`); `ACT_LOG` no es submódulo. (AC-001, ajuste 2026-11-17) | Historial de activaciones |
| Horario de temporada | Tipo de horario de la malla horaria, marcado con su propia opción, que se trabaja los 7 días sin descanso y permite hasta las horas adicionales de temporada por encima de jornada + extras. Las fechas y las horas adicionales vienen de los parámetros del API, y el back solo lo deja asignar dentro de esas fechas. (MH-001; antes «Horario de diciembre») | Horario especial (motivo y vigencia) y Horario con festivos |
| Horas por compensar | Horas de una semana con Horario de temporada que pasan de jornada + extras, hasta las horas adicionales. El API las devuelve como `horasCompensar` en tipos y asignaciones; se compensan en enero o se liquidan fuera de MH-001. (MH-001; antes «Pendiente por compensatorio») | Horas extras: las horas por compensar no se pagan como extras |

## Decisiones (ADR)
