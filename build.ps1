$ErrorActionPreference = "Continue"

# check if docker is running
docker info > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Starting Docker Desktop..."
    Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    do {
        Start-Sleep -Seconds 2
        docker info > $null 2>&1
    } while ($LASTEXITCODE -ne 0)
    Write-Host "Docker is ready."
}

$ErrorActionPreference = "Stop"
if ($args[0] -eq "n") {
    docker compose build --no-cache
} else {
    docker compose build
}
docker compose up -d
docker exec -it ubu /bin/bash
