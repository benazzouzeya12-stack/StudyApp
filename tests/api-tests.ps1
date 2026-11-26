param([string]$BaseUrl = "http://localhost:5094")
$base = $BaseUrl
$script:pass = 0
$script:fail = 0

function Check($name, $ok) {
  if ($ok) { Write-Host "[PASS] $name" -ForegroundColor Green; $script:pass++ }
  else { Write-Host "[FAIL] $name" -ForegroundColor Red; $script:fail++ }
}

function Call($method, $path, $body, $token) {
  $h = @{}
  if ($token) { $h["Authorization"] = "Bearer $token" }
  try {
    $p = @{ Method = $method; Uri = "$base$path"; Headers = $h; UseBasicParsing = $true }
    if ($body) {
      $p.Body = ConvertTo-Json -InputObject $body -Depth 6
      $p.ContentType = "application/json"
    }
    $r = Invoke-WebRequest @p
    $data = $null
    if ($r.Content) { $data = $r.Content | ConvertFrom-Json }
    return @{ Code = [int]$r.StatusCode; Data = $data }
  } catch {
    $code = 0
    if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
    return @{ Code = $code; Data = $null }
  }
}

$id = Get-Random -Minimum 10000 -Maximum 99999
$email = "t$id@test.com"
$user = "t$id"

Write-Host "=== Authentification ===" -ForegroundColor Cyan
$reg = Call "POST" "/api/auth/register" @{ firstName = "Test"; lastName = "User"; username = $user; email = $email; password = "123456"; country = "TN" } $null
Check "Inscription (200 + token)" ($reg.Code -eq 200 -and $reg.Data.token)
$dup = Call "POST" "/api/auth/register" @{ firstName = "Test"; lastName = "User"; username = "x$user"; email = $email; password = "123456" } $null
Check "Email deja utilise (409)" ($dup.Code -eq 409)
$short = Call "POST" "/api/auth/register" @{ firstName = "A"; lastName = "B"; username = "y$user"; email = "y$email"; password = "123" } $null
Check "Mot de passe trop court (400)" ($short.Code -eq 400)
$login = Call "POST" "/api/auth/login" @{ email = $email; password = "123456" } $null
Check "Connexion (200)" ($login.Code -eq 200)
$token = $login.Data.token
$bad = Call "POST" "/api/auth/login" @{ email = $email; password = "mauvais" } $null
Check "Mauvais mot de passe (401)" ($bad.Code -eq 401)
$noTok = Call "GET" "/api/users/profile" $null $null
Check "Profil sans token (401)" ($noTok.Code -eq 401)
$prof = Call "GET" "/api/users/profile" $null $token
Check "Profil avec token (200)" ($prof.Code -eq 200 -and $prof.Data.username -eq $user)

Write-Host "=== Matieres et seances ===" -ForegroundColor Cyan
$sub = Call "POST" "/api/subjects" @{ name = "Maths"; color = "#4F46E5" } $token
Check "Creation matiere (200)" ($sub.Code -eq 200)
$subDup = Call "POST" "/api/subjects" @{ name = "Maths" } $token
Check "Matiere en double (409)" ($subDup.Code -eq 409)
$start = Call "POST" "/api/sessions/start" @{ mode = "Focus"; subjectId = $sub.Data.id; targetMinutes = 25 } $token
Check "Demarrer une seance (200, Running)" ($start.Code -eq 200 -and $start.Data.status -eq "Running")
$start2 = Call "POST" "/api/sessions/start" @{ mode = "Focus" } $token
Check "Deux seances simultanees refusees (409)" ($start2.Code -eq 409)
$pause = Call "POST" "/api/sessions/pause" $null $token
Check "Pause (200, Paused)" ($pause.Code -eq 200 -and $pause.Data.status -eq "Paused")
$resume = Call "POST" "/api/sessions/resume" $null $token
Check "Reprise (200, Running)" ($resume.Code -eq 200 -and $resume.Data.status -eq "Running")
$cur = Call "GET" "/api/sessions/current" $null $token
Check "Seance en cours recuperable (200)" ($cur.Code -eq 200)
$stop = Call "POST" "/api/sessions/stop" $null $token
Check "RG01: seance de moins d'1 min rejetee" ($stop.Code -eq 200 -and $stop.Data.status -eq "Rejected" -and $stop.Data.isValid -eq $false)
$stopNone = Call "POST" "/api/sessions/stop" $null $token
Check "Arreter sans seance active (404)" ($stopNone.Code -eq 404)
$hist = Call "GET" "/api/sessions/history" $null $token
Check "Historique (1 seance)" ($hist.Code -eq 200 -and @($hist.Data).Count -eq 1)

Write-Host "=== Synchronisation hors ligne ===" -ForegroundColor Cyan
$startAt = (Get-Date).ToUniversalTime().AddSeconds(-125).ToString("o")
$stopAt = (Get-Date).ToUniversalTime().AddSeconds(-5).ToString("o")
$events = @{ events = @(
  @{ type = "start"; at = $startAt; mode = "Focus"; subjectId = $null; targetMinutes = $null },
  @{ type = "stop"; at = $stopAt; key = $startAt }
) }
$sync = Call "POST" "/api/sessions/sync" $events $token
Check "Sync: evenements acceptes" ($sync.Code -eq 200 -and $sync.Data.results[0].ok -and $sync.Data.results[1].ok)
$st1 = Call "GET" "/api/statistics/dashboard" $null $token
Check "Sync: seance validee comptee (1 seance)" ($st1.Data.sessionsCount -eq 1)
$sync2 = Call "POST" "/api/sessions/sync" $events $token
$st2 = Call "GET" "/api/statistics/dashboard" $null $token
Check "RG03: renvoi des memes evenements sans double comptage" ($sync2.Code -eq 200 -and $st2.Data.sessionsCount -eq 1)
$future = (Get-Date).ToUniversalTime().AddHours(1).ToString("o")
$syncBad = Call "POST" "/api/sessions/sync" @{ events = @( @{ type = "start"; at = $future; mode = "Focus" } ) } $token
Check "RG03: horodatage futur refuse" ($syncBad.Code -eq 200 -and $syncBad.Data.results[0].ok -eq $false)

Write-Host "=== Challenges ===" -ForegroundColor Cyan
$s = (Get-Date).ToUniversalTime().ToString("o")
$e = (Get-Date).ToUniversalTime().AddDays(7).ToString("o")
$ch = Call "POST" "/api/challenges" @{ title = "Test"; type = "TimeGoal"; goalMinutes = 60; startDate = $s; endDate = $e } $token
Check "Creation challenge (200, code a 6 caracteres)" ($ch.Code -eq 200 -and $ch.Data.code.Length -eq 6)
$u2 = "u$id"
$reg2 = Call "POST" "/api/auth/register" @{ firstName = "Autre"; lastName = "User"; username = $u2; email = "$u2@test.com"; password = "123456" } $null
$token2 = $reg2.Data.token
$noPart = Call "GET" "/api/challenges/$($ch.Data.id)/ranking" $null $token2
Check "Classement interdit aux non-participants (403)" ($noPart.Code -eq 403)
$join = Call "POST" "/api/challenges/join-by-code" @{ code = $ch.Data.code } $token2
Check "Rejoindre par code (200)" ($join.Code -eq 200)
$join2 = Call "POST" "/api/challenges/join-by-code" @{ code = $ch.Data.code } $token2
Check "Rejoindre deux fois (409)" ($join2.Code -eq 409)
$joinBad = Call "POST" "/api/challenges/join-by-code" @{ code = "ZZZZZZ" } $token2
Check "Code inconnu (404)" ($joinBad.Code -eq 404)
$rank = Call "GET" "/api/challenges/$($ch.Data.id)/ranking" $null $token
Check "Classement (2 participants)" ($rank.Code -eq 200 -and @($rank.Data.ranking).Count -eq 2)

Write-Host "=== Study Rooms ===" -ForegroundColor Cyan
$room = Call "POST" "/api/rooms" @{ name = "Revision"; isPublic = $false } $token
Check "Rooms: creation (200, code a 6 caracteres)" ($room.Code -eq 200 -and $room.Data.code.Length -eq 6)
$notMember = Call "GET" "/api/rooms/$($room.Data.id)" $null $token2
Check "Rooms: acces refuse aux non-membres (403)" ($notMember.Code -eq 403)
$rj = Call "POST" "/api/rooms/join-by-code" @{ code = $room.Data.code } $token2
Check "Rooms: rejoindre par code (200)" ($rj.Code -eq 200)
$rj2 = Call "POST" "/api/rooms/join-by-code" @{ code = $room.Data.code } $token2
Check "Rooms: rejoindre deux fois (409)" ($rj2.Code -eq 409)
$msg = Call "POST" "/api/rooms/$($room.Data.id)/messages" @{ text = "Salut tout le monde" } $token2
Check "Rooms: envoi d'un message (200)" ($msg.Code -eq 200)
$emptyMsg = Call "POST" "/api/rooms/$($room.Data.id)/messages" @{ text = "   " } $token2
Check "Rooms: message vide refuse (400)" ($emptyMsg.Code -eq 400)
$msgs = Call "GET" "/api/rooms/$($room.Data.id)/messages" $null $token
Check "Rooms: lecture des messages" ($msgs.Code -eq 200 -and @($msgs.Data).Count -eq 1 -and @($msgs.Data)[0].text -eq "Salut tout le monde")
$det = Call "GET" "/api/rooms/$($room.Data.id)" $null $token
Check "Rooms: 2 participants avec statut" ($det.Code -eq 200 -and @($det.Data.participants).Count -eq 2 -and @($det.Data.participants)[0].status)
$lv = Call "POST" "/api/rooms/$($room.Data.id)/leave" $null $token2
Check "Rooms: quitter la salle (200)" ($lv.Code -eq 200)
$afterLeave = Call "GET" "/api/rooms/$($room.Data.id)/messages" $null $token2
Check "Rooms: plus d'acces apres avoir quitte (403)" ($afterLeave.Code -eq 403)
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
Write-Host "=== Badges ===" -ForegroundColor Cyan
$chk = Call "POST" "/api/achievements/check" $null $token
Check "Attribution automatique des badges (200)" ($chk.Code -eq 200)
$ach = Call "GET" "/api/achievements" $null $token
Check "Liste des badges (5 badges)" ($ach.Code -eq 200 -and @($ach.Data).Count -eq 5)

Write-Host ""
$color = "Green"
if ($script:fail -gt 0) { $color = "Red" }
Write-Host "Resultat: $($script:pass) reussis, $($script:fail) echoues" -ForegroundColor $color



