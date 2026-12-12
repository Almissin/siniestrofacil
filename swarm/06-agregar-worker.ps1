# agregar un nodo worker al swarm usando un contenedor docker in docker
# el contenedor actua como un segundo equipo del cluster dentro del mismo pc
# ejecutar despues de 01 02 y 03 desde la raiz del repositorio con
#   powershell -ExecutionPolicy Bypass -File swarm\06-agregar-worker.ps1

param(
    [string]$Nombre = "sf-worker1"
)

# seguir aunque docker escriba avisos en la salida de error y validar con LASTEXITCODE
$ErrorActionPreference = "Continue"
$imagenes = @("ms-usuarios", "ms-denuncias", "ms-polizas", "ms-talleres")

# validar que este equipo sea manager de un swarm activo
$esManager = docker info --format "{{.Swarm.ControlAvailable}}"
if ($esManager -ne "true") { throw "Este equipo no es manager. Ejecuta antes swarm\01-iniciar-swarm.ps1" }

# obtener la direccion del manager y el token para unir workers
$direccion = docker info --format "{{.Swarm.NodeAddr}}"
$token = docker swarm join-token -q worker
Write-Host "Manager en $direccion"

# crear el contenedor docker in docker si aun no existe
$existe = docker ps -a --filter "name=^$Nombre$" --format "{{.Names}}"
if (-not $existe) {
    Write-Host "Creando el nodo $Nombre..."
    docker run -d --privileged --name $Nombre --hostname $Nombre docker:27-dind | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "No se pudo crear el contenedor $Nombre" }
}

# esperar a que el docker interno responda
for ($i = 0; $i -lt 30; $i++) {
    docker exec $Nombre docker info *> $null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 2
}

# copiar las imagenes al worker porque no estan publicadas en un registro
# usar cmd porque la tuberia de cmd no altera los datos binarios como la de powershell
foreach ($imagen in $imagenes) {
    Write-Host "Copiando la imagen $imagen al nodo $Nombre..."
    cmd /c "docker save $imagen | docker exec -i $Nombre docker load"
}

# validar que el worker tenga las cuatro imagenes antes de unirlo
$cargadas = docker exec $Nombre docker image ls --format "{{.Repository}}"
foreach ($imagen in $imagenes) {
    if ($cargadas -notcontains $imagen) { throw "La imagen $imagen no quedo cargada en $Nombre" }
}
Write-Host "Las cuatro imagenes quedaron cargadas en $Nombre."

# unir el contenedor al swarm como worker si aun no pertenece
$estado = docker exec $Nombre docker info --format "{{.Swarm.LocalNodeState}}"
if ($estado -ne "active") {
    docker exec $Nombre docker swarm join --token $token "${direccion}:2377"
    if ($LASTEXITCODE -ne 0) { throw "El nodo $Nombre no pudo unirse al swarm" }
}

# repartir de nuevo las replicas para que algunas pasen al worker
foreach ($imagen in $imagenes) {
    docker service update --force --detach "siniestrofacil_$imagen" | Out-Null
}

Write-Host ""
Write-Host "Nodos del cluster"
docker node ls
Write-Host ""
Write-Host "Las replicas se reparten en 1 a 2 minutos. Revisa la columna NODE con"
Write-Host "  docker service ps siniestrofacil_ms-usuarios --filter desired-state=running"
