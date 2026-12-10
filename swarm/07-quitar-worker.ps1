# sacar el nodo worker del swarm y borrar su contenedor docker in docker
# ejecutar desde la raiz del repositorio con
#   powershell -ExecutionPolicy Bypass -File swarm\07-quitar-worker.ps1

param(
    [string]$Nombre = "sf-worker1"
)

# seguir aunque docker escriba avisos en la salida de error y validar con LASTEXITCODE
$ErrorActionPreference = "Continue"

# vaciar el nodo para que sus replicas vuelvan al manager
docker node update --availability drain $Nombre | Out-Null
Write-Host "Moviendo las replicas de $Nombre al manager..."
Start-Sleep -Seconds 20

# sacar el nodo del cluster y borrar el contenedor
docker exec $Nombre docker swarm leave --force
docker rm -f $Nombre | Out-Null
docker node rm --force $Nombre | Out-Null

docker node ls
