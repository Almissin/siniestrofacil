# Justificación del uso de Inteligencia Artificial — SiniestroFácil (EP3, JVY0101)

Documento grupal exigido en el anuncio del 21/11/2026. Cada integrante completa **su propia sección** con las herramientas, las etapas y los prompts que realmente usó. No dejar campos vacíos al entregar.

## Equipo

| Integrante | Rol en el proyecto |
|---|---|
| Roberto Bustamante | [completar] |
| Alex Messin De La Cruz | [completar] |

## Cómo leer las secciones

- **Herramientas:** nombre de la herramienta y versión o plan cuando corresponda (por ejemplo, Claude, ChatGPT, GitHub Copilot, Postman AI).
- **Etapas:** en qué parte del proyecto se usó la IA. Usar los nombres de la guía: Dockerfile, docker-compose y Swarm, pipeline CI/CD, serverless (Lambda, SQS, API Gateway), pruebas Postman, documentación README, guion y video.
- **Prompts:** los prompts principales, resumidos o copiados. Incluir qué se obtuvo y qué se corrigió o verificó antes de usarlo.

---

## Integrante 1 — Roberto Bustamante

### Herramientas utilizadas
- [completar]

### Etapas del proyecto en que se usó la IA
- [completar]

### Prompts principales

| # | Etapa | Herramienta | Prompt (resumido o textual) | Resultado y verificación |
|---|---|---|---|---|
| 1 | [completar] | [completar] | [completar] | [completar] |
| 2 | [completar] | [completar] | [completar] | [completar] |

### Declaración
Declaro que la información de esta sección es verdadera y que revisé y comprendí el código o el contenido generado con IA antes de incorporarlo al proyecto.

Firma: ____________________  Fecha: __________

---

## Integrante 2 — Alex Messin De La Cruz

### Herramientas utilizadas
- Claude (Anthropic), en el proyecto "Java" de claude.ai con acceso a la carpeta local del repositorio

### Etapas del proyecto en que se usó la IA
- Pipeline CI/CD con GitHub Actions hacia AWS
- Serverless: API Gateway, Lambda autorizadora, SQS con DLQ y Lambda consumidora
- Dockerfile multi-stage y Docker Swarm, incluido el nodo worker y la prueba de carga
- Documentación README, diagrama de arquitectura y guiones de los videos

### Prompts principales

| # | Etapa | Herramienta | Prompt (resumido o textual) | Resultado y verificación |
|---|---|---|---|---|
| 1 | Pipeline CI/CD | Claude | "puedes realizar las tareas del 1 al 8" (pipeline de despliegue a AWS vistas en clase) | Workflow de dos jobs. Verificado con las ejecuciones en verde en GitHub Actions y los recursos creados en la consola de AWS |
| 2 | Serverless | Claude | "continuemos con este diseño, hazlo y guiame paso a paso" (SQS + Lambda + API Gateway en SiniestroFácil) | Autorizador, cola, DLQ y Lambda consumidora. Probado con Postman: 401 sin token, 201 con folio, TALLER_ASIGNADO y RECHAZADA en CloudWatch |
| 3 | Docker y Swarm | Claude | "la fecha es para el sábado 28, parte por el docker swarm, vamos a probar el swarm en mi equipo" | Stack con réplicas, secret y configs. Probado en mi PC escalando a 4 réplicas y volviendo a 2 |
| 4 | Diagnóstico | Claude | "porque en el GET no sale RECHAZADA" | Se encontró el desencadenador SQS desactivado por el Learner Lab. Se reactivó en la consola y se agregó un paso al pipeline |
| 5 | EFT | Claude | "revisa la rubrica y verifica que cumpla lo que pide" y "completa los cambios respecto de la EP3" | Nodo worker, prueba de carga, diagrama y flujo Git. Pendiente de verificar al grabar el video |

### Declaración
Declaro que la información de esta sección es verdadera y que revisé y comprendí el código o el contenido generado con IA antes de incorporarlo al proyecto.

Firma: ____________________  Fecha: __________
