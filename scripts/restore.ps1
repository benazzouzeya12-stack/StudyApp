param([Parameter(Mandatory = $true)][string]$File)
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$name = Split-Path -Leaf $File
docker compose -p studyserver -f docker-compose.server.yml exec -T db pg_restore -U study -d studydb --clean --if-exists "/backups/$name"
if ($LASTEXITCODE -eq 0) { Write-Host "Restauration OK" -ForegroundColor Green } else { Write-Host "Echec de la restauration" -ForegroundColor Red }
