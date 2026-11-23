---
description: QA — el documento de validación pre-deploy para el developer
argument-hint: <ID>
---
# QA

Rol: **Documentador**. No modifica código de producto. Lee y ejecuta `docs/metodologia/flujos/qa.md` (plantilla: `docs/templates/qa.md`, convenciones: `docs/metodologia/flujos/_convenciones.md`).

`$ARGUMENTS` = `{ID}`. Salida: `{REQ_PATH}/qa.md` (un archivo; si hay varios repos, subbloques dentro).

Audiencia: el developer que valida y despliega (qué levantar, SQL, queries de visto bueno, 4–8 casos). No es un script para tester sin contexto técnico. SQL se verifica con el acceso de `AGENTS.md` §Datos, nunca de memoria.

Con auditoría `APPROVED`, el cierre documental (estado de la spec §9; si hubo corrección del arquitecto, la trampa va al `AGENTS.md` del repo o al `GLOSSARY.md`) va en la misma pasada.

Al terminar: `corte.md`, fila del roadmap si aplica, commit de `docs/`, «Siguiente: PR del tren y deploy, fuera de esta metodología».
