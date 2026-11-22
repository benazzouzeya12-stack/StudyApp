$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
New-Item -ItemType Directory -Force backups | Out-Null
$ts = Get-Date -Format "yyyyMMdd_HHmmss"
docker compose -p studyserver -f docker-compose.server.yml exec -T db pg_dump -U study -d studydb -F c -f "/backups/studydb_$ts.dump"
if ($LASTEXITCODE -eq 0) {
  Write-Host "Sauvegarde OK: backups\studydb_$ts.dump" -ForegroundColor Green
} else {
  Write-Host "Echec de la sauvegarde" -ForegroundColor Red
  exit 1
}
# garde les 14 dernieres sauvegardes
Get-ChildItem backups\*.dump | Sort-Object LastWriteTime -Descending | Select-Object -Skip 14 | Remove-Item
