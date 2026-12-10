# Flujo de trabajo con Git — SiniestroFácil

## Ramas

| Rama | Uso | Quién integra |
| --- | --- | --- |
| `main` | Versión estable y entregada. Un push que toca `ms-denuncias/` o `lambda-denuncias/` despliega en AWS | Pull request desde `develop` |
| `develop` | Integración del trabajo de ambos integrantes | Pull request desde cada `feature/*` |
| `feature/<tema>` | Una funcionalidad o entrega puntual | Su autor |

Ramas del historial del proyecto:

| Rama | Contenido |
| --- | --- |
| `feature/ep2-cuatro-microservicios` | Los cuatro microservicios Spring Boot de la EP2 |
| `siniestrofacil-EP3-actualizado` | Aportes de Roberto en la EP3: `doc/uso-ia.md` y `lambda-denuncias/README.md` |
| `robstar` | Rama personal de trabajo de Roberto |

## Formato de los commits

`tipo: descripción en minúscula`

| Tipo | Cuándo |
| --- | --- |
| `feat` | Funcionalidad nueva |
| `fix` | Corrección de un error |
| `docs` | README, guías y diagramas |
| `test` | Pruebas |
| `ci` | Pipeline de GitHub Actions |
| `chore` | Scripts, configuración y limpieza |

## Trabajar una funcionalidad

```powershell
git checkout develop
git pull
git checkout -b feature/swarm-worker
# hacer cambios
git add swarm/
git commit -m "feat: nodo worker docker-in-docker para el swarm"
git push -u origin feature/swarm-worker
```

En GitHub se abre un **pull request** de `feature/swarm-worker` hacia `develop`, el compañero lo revisa y se hace *merge*. Al cerrar una entrega se abre otro pull request de `develop` hacia `main`.

## Ordenar el repositorio para la EFT

Ejecutar una vez, desde la raíz del repositorio, después de guardar los cambios de la EFT:

```powershell
# 1 crear la rama de la eft con todos los cambios
git checkout -b feature/eft-cierre
git add -A
git commit -m "feat: worker docker-in-docker, prueba de carga, diagrama y documentacion eft"
git push -u origin feature/eft-cierre

# 2 en GitHub abrir pull request feature/eft-cierre hacia main y hacer merge

# 3 dejar develop igual que main
git checkout main
git pull
git checkout develop
git pull
git merge main
git push

# 4 comprobar
git log --oneline --graph --all -15
```

Los archivos de la rama `siniestrofacil-EP3-actualizado` ya quedaron incorporados en `feature/eft-cierre`, así que esa rama queda integrada en `main` en el paso 2.
