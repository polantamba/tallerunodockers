<#
    Construye y publica en Docker Hub las 4 imagenes del proyecto final.
    Requiere haber ejecutado antes: docker login -u oliver21dilan
#>

$ErrorActionPreference = 'Stop'

$DOCKER_USER = "oliver21dilan"
$VERSION = "1.0"
$PLATFORM = "linux/amd64"

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

$services = @(
    @{ Name = "frontend";  Path = "frontend";  Repo = "proyecto_final_frontend" },
    @{ Name = "backend";   Path = "backend";   Repo = "proyecto_final_backend" },
    @{ Name = "database";  Path = "database";  Repo = "proyecto_final_database" },
    @{ Name = "dashboard"; Path = "dashboard"; Repo = "proyecto_final_dashboard" }
)

Write-Host "============================================================" -ForegroundColor Yellow
Write-Host " Recuerda haber ejecutado antes: docker login -u $DOCKER_USER" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Yellow

Write-Host "`n--- FASE 1: build de las 4 imagenes (--platform $PLATFORM) ---`n" -ForegroundColor Cyan

foreach ($svc in $services) {
    $image = "$DOCKER_USER/$($svc.Repo)"
    Write-Host "==> Construyendo $($svc.Name): $image`:$VERSION y $image`:latest" -ForegroundColor Cyan

    docker build --platform $PLATFORM -t "$image`:$VERSION" -t "$image`:latest" "$($svc.Path)"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "`nERROR: el build de '$($svc.Name)' fallo (exit code $LASTEXITCODE). Abortando." -ForegroundColor Red
        exit 1
    }

    Write-Host "==> Build de $($svc.Name) OK`n" -ForegroundColor Green
}

Write-Host "--- FASE 2: push de las 8 etiquetas a Docker Hub ---`n" -ForegroundColor Cyan

foreach ($svc in $services) {
    $image = "$DOCKER_USER/$($svc.Repo)"
    foreach ($tag in @($VERSION, "latest")) {
        Write-Host "==> Publicando $image`:$tag" -ForegroundColor Cyan

        docker push "$image`:$tag"

        if ($LASTEXITCODE -ne 0) {
            Write-Host "`nERROR: el push de '$image`:$tag' fallo (exit code $LASTEXITCODE). Abortando." -ForegroundColor Red
            exit 1
        }
    }
}

Write-Host "`n============================================================" -ForegroundColor Green
Write-Host " Las 8 etiquetas se publicaron correctamente en Docker Hub." -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
