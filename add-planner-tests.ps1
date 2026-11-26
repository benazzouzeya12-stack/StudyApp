$f = "tests\api-tests.ps1"
if (-not (Test-Path $f)) { Write-Host "Lance ce script depuis le dossier StudyApp" -ForegroundColor Red; exit 1 }
$t = Get-Content $f -Raw
if ($t -match "=== Planificateur ===") {
  Write-Host "Les tests Planificateur existent deja." -ForegroundColor Yellow
  exit 0
}
$blk = @'
Write-Host "=== Planificateur ===" -ForegroundColor Cyan
$due = (Get-Date).ToUniversalTime().AddDays(2).ToString("o")
$task = Call "POST" "/api/tasks" @{ title = "Reviser chap 1"; dueAt = $due; estimatedMinutes = 45; priority = "High"; subjectId = $sub.Data.id } $token
Check "Planner: creation tache (200)" ($task.Code -eq 200 -and $task.Data.priority -eq "High")
$badPrio = Call "POST" "/api/tasks" @{ title = "X"; dueAt = $due; estimatedMinutes = 10; priority = "Urgent" } $token
Check "Planner: priorite invalide (400)" ($badPrio.Code -eq 400)
$past = (Get-Date).ToUniversalTime().AddDays(-1).ToString("o")
$late = Call "POST" "/api/tasks" @{ title = "En retard"; dueAt = $past; estimatedMinutes = 20; priority = "Low" } $token
$tl = Call "GET" "/api/tasks" $null $token
$lateItem = @($tl.Data) | Where-Object { $_.title -eq "En retard" }
Check "Planner: tache en retard detectee" ($tl.Code -eq 200 -and @($tl.Data).Count -eq 2 -and $lateItem.isOverdue -eq $true)
$sLink = Call "POST" "/api/sessions/start" @{ mode = "Stopwatch"; taskId = $task.Data.id } $token
Check "Planner: seance liee a la tache" ($sLink.Code -eq 200 -and $sLink.Data.taskId -eq $task.Data.id)
$null = Call "POST" "/api/sessions/stop" $null $token
$other = Call "POST" "/api/tasks/$($task.Data.id)/complete" $null $token2
Check "Planner: tache d'un autre utilisateur (404)" ($other.Code -eq 404)
$done = Call "POST" "/api/tasks/$($task.Data.id)/complete" $null $token
Check "Planner: terminer une tache" ($done.Code -eq 200 -and $done.Data.isDone -eq $true)
$del = Call "DELETE" "/api/tasks/$($late.Data.id)" $null $token
Check "Planner: supprimer une tache (200)" ($del.Code -eq 200)

'@
$marker = 'Write-Host "=== Badges ===" -ForegroundColor Cyan'
if ($t -notmatch [regex]::Escape($marker)) { Write-Host "Marqueur Badges introuvable" -ForegroundColor Red; exit 1 }
$t = $t.Replace($marker, $blk + $marker)
Set-Content -Encoding utf8 $f $t
Write-Host "8 tests Planificateur ajoutes." -ForegroundColor Green
