# generar carga sobre ms-denuncias y registrar el consumo de cada replica
# usa la herramienta hey dentro de la red overlay para que el balanceo de swarm reparta las peticiones
# ejecutar con el stack desplegado desde la raiz del repositorio con
#   powershell -ExecutionPolicy Bypass -File swarm\08-prueba-carga.ps1 -Peticiones 2000 -Concurrencia 50

param(
    [int]$Peticiones = 2000,
    [int]$Concurrencia = 50
)

# seguir aunque docker escriba avisos en la salida de error y validar con LASTEXITCODE
$ErrorActionPreference = "Continue"
$carpeta = Join-Path $PSScriptRoot "resultados"
New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
$marca = Get-Date -Format "yyyyMMdd-HHmmss"

# obtener un token de administrador desde ms-usuarios
$cuerpo = @{ email = "admin@siniestrofacil.cl"; password = "Admin123!" } | ConvertTo-Json
$login = Invoke-RestMethod -Method Post -Uri "http://localhost:8080/auth/login" -ContentType "application/json" -Body $cuerpo
$token = $login.token
Write-Host "Token de administrador obtenido."

# mostrar cuantas replicas reciben la carga
$replicas = docker service ls --filter "name=siniestrofacil_ms-denuncias" --format "{{.Replicas}}"
Write-Host "Replicas de ms-denuncias $replicas"

# tomar una muestra de consumo antes de la carga
Write-Host ""
Write-Host "Consumo antes de la carga"
docker stats --no-stream --format "table {{.Name}}`t{{.CPUPerc}}`t{{.MemUsage}}" | Select-String "NAME|ms-denuncias"

# registrar el consumo cada 2 segundos en segundo plano mientras dura la carga
$archivoStats = Join-Path $carpeta "stats-$marca.csv"
"hora,contenedor,cpu,memoria" | Out-File -Encoding utf8 $archivoStats
$muestreo = Start-Job -ArgumentList $archivoStats -ScriptBlock {
    param($destino)
    while ($true) {
        $hora = Get-Date -Format "HH:mm:ss"
        docker stats --no-stream --format "{{.Name}},{{.CPUPerc}},{{.MemUsage}}" |
            Where-Object { $_ -like "*ms-denuncias*" } |
            ForEach-Object { "$hora,$_" | Out-File -Append -Encoding utf8 $destino }
        # sumar las replicas que corren dentro del nodo worker si existe
        docker exec sf-worker1 docker stats --no-stream --format "worker/{{.Name}},{{.CPUPerc}},{{.MemUsage}}" 2>$null |
            Where-Object { $_ -like "*ms-denuncias*" } |
            ForEach-Object { "$hora,$_" | Out-File -Append -Encoding utf8 $destino }
        Start-Sleep -Seconds 2
    }
}

# lanzar la carga contra el nombre del servicio dentro de la red del stack
Write-Host ""
Write-Host "Enviando $Peticiones peticiones GET /denuncias con $Concurrencia usuarios simultaneos..."
$archivoHey = Join-Path $carpeta "hey-$marca.txt"
docker run --rm --network siniestrofacil_red williamyeh/hey `
    -n $Peticiones -c $Concurrencia `
    -H "Authorization: Bearer $token" `
    http://ms-denuncias:8081/denuncias | Tee-Object -Variable salidaHey
# guardar el resultado en utf8 para que se pueda leer en cualquier editor
$salidaHey | Out-File -Encoding utf8 $archivoHey

# avisar si alguna respuesta no fue 200
if (($salidaHey -join "`n") -match "\[(4|5)\d\d\]") {
    Write-Warning "Hubo respuestas con error. Revisa que el token sea valido y que las replicas esten listas."
}

# detener el muestreo y resumir el maximo de cpu por replica
Stop-Job $muestreo; Remove-Job $muestreo
Write-Host ""
Write-Host "CPU maxima por replica durante la carga"
Import-Csv $archivoStats | Group-Object contenedor | ForEach-Object {
    $maximo = ($_.Group | ForEach-Object { [double]($_.cpu -replace "%", "") } | Measure-Object -Maximum).Maximum
    "{0,-60} {1,8:N1} %" -f $_.Name, $maximo
}

Write-Host ""
Write-Host "Resultados guardados en $carpeta"
