using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Dtos;
using StudyApi.Models;

namespace StudyApi.Controllers;

[ApiController]
[Authorize]
[Route("api/sessions")]
public class SessionsController(AppDbContext db) : ControllerBase
{
    private const int MinValidSeconds = 60;          // RG01: duree minimale
    private const int MaxValidSeconds = 12 * 3600;   // RG03: duree maximale

    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private Task<StudySession?> GetActive() =>
        db.StudySessions.Include(s => s.Subject)
          .FirstOrDefaultAsync(s => s.UserId == UserId &&
              (s.Status == SessionStatus.Running || s.Status == SessionStatus.Paused));

    [HttpPost("start")]
    public async Task<IActionResult> Start(StartSessionRequest req)
    {
        if (await GetActive() is not null)
            return Conflict(new { error = "Une seance est deja en cours." });

        if (req.TargetMinutes is < 1 or > 720)
            return BadRequest(new { error = "Duree cible invalide (1 a 720 minutes)." });

        if (req.SubjectId is not null &&
            !await db.Subjects.AnyAsync(s => s.Id == req.SubjectId && s.UserId == UserId))
            return BadRequest(new { error = "Matiere introuvable." });

        if (req.TaskId is not null &&
            !await db.StudyTasks.AnyAsync(x => x.Id == req.TaskId && x.UserId == UserId))
            return BadRequest(new { error = "Tache introuvable." });

        var session = new StudySession
        {
            UserId = UserId,
            SubjectId = req.SubjectId,
            TaskId = req.TaskId,
            Mode = req.Mode,
            TargetMinutes = req.TargetMinutes,
            Status = SessionStatus.Running,
            StartedAt = DateTime.UtcNow
        };
        db.StudySessions.Add(session);
        await db.SaveChangesAsync();
        await db.Entry(session).Reference(s => s.Subject).LoadAsync();

        return Ok(ToDto(session));
    }

    [HttpPost("pause")]
    public async Task<IActionResult> Pause()
    {
        var s = await GetActive();
        if (s is null) return NotFound(new { error = "Aucune seance active." });
        if (s.Status != SessionStatus.Running)
            return Conflict(new { error = "La seance est deja en pause." });

        s.Status = SessionStatus.Paused;
        s.PausedAt = DateTime.UtcNow;
        await db.SaveChangesAsync();
        return Ok(ToDto(s));
    }

    [HttpPost("resume")]
    public async Task<IActionResult> Resume()
    {
        var s = await GetActive();
        if (s is null) return NotFound(new { error = "Aucune seance active." });
        if (s.Status != SessionStatus.Paused)
            return Conflict(new { error = "La seance n'est pas en pause." });

        s.PausedSeconds += (int)(DateTime.UtcNow - s.PausedAt!.Value).TotalSeconds;
        s.PausedAt = null;
        s.Status = SessionStatus.Running;
        await db.SaveChangesAsync();
        return Ok(ToDto(s));
    }

    [HttpPost("stop")]
    public async Task<IActionResult> Stop()
    {
        var s = await GetActive();
        if (s is null) return NotFound(new { error = "Aucune seance active." });

        // si la seance est en pause, elle se termine au moment de la pause
        var end = s.Status == SessionStatus.Paused ? s.PausedAt!.Value : DateTime.UtcNow;
        var seconds = (int)(end - s.StartedAt).TotalSeconds - s.PausedSeconds;

        s.PausedAt = null;
        s.EndedAt = end;
        s.DurationSeconds = Math.Max(seconds, 0);                       // pas de duree negative
        s.IsValid = seconds >= MinValidSeconds && seconds <= MaxValidSeconds;
        s.Status = s.IsValid ? SessionStatus.Completed : SessionStatus.Rejected;

        if (s.IsValid)
        {
            var user = await db.Users.FindAsync(UserId);
            if (user is not null)
            {
                user.Xp += seconds / 60;
                user.Level = 1 + user.Xp / 100;
            }
        }

        await db.SaveChangesAsync();
        return Ok(ToDto(s));
    }

    [HttpGet("current")]
    public async Task<IActionResult> Current()
    {
        var s = await GetActive();
        return s is null ? NoContent() : Ok(ToDto(s));
    }

    [HttpGet("history")]
    public async Task<IActionResult> History(int page = 1, int pageSize = 20)
    {
        page = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 100);

        var items = await db.StudySessions.Include(s => s.Subject)
            .Where(s => s.UserId == UserId &&
                (s.Status == SessionStatus.Completed || s.Status == SessionStatus.Rejected))
            .OrderByDescending(s => s.StartedAt)
            .Skip((page - 1) * pageSize).Take(pageSize)
            .ToListAsync();

        return Ok(items.Select(ToDto));
    }

    private static object R(string type, bool ok, string? error = null) => new { type, ok, error };

    private async Task<StudySession?> FindByKey(string? key)
    {
        if (!DateTime.TryParse(key, System.Globalization.CultureInfo.InvariantCulture,
                System.Globalization.DateTimeStyles.AdjustToUniversal |
                System.Globalization.DateTimeStyles.AssumeUniversal, out var k))
            return null;
        var lo = k.AddMilliseconds(-1);
        var hi = k.AddMilliseconds(1);
        return await db.StudySessions.Include(s => s.Subject)
            .FirstOrDefaultAsync(s => s.UserId == UserId && s.StartedAt >= lo && s.StartedAt <= hi);
    }

    // Synchronisation des evenements enregistres hors ligne (idempotent)
    [HttpPost("sync")]
    public async Task<IActionResult> Sync(SyncRequest req)
    {
        var results = new List<object>();
        SessionDto? lastStopped = null;
        var now = DateTime.UtcNow;

        foreach (var ev in (req.Events ?? new List<SyncEvent>()).Take(200))
        {
            var type = (ev.Type ?? "").Trim().ToLowerInvariant();
            var at = ev.At.Kind == DateTimeKind.Utc ? ev.At
                   : ev.At.Kind == DateTimeKind.Local ? ev.At.ToUniversalTime()
                   : DateTime.SpecifyKind(ev.At, DateTimeKind.Utc);
            at = new DateTime(at.Ticks - at.Ticks % 10, DateTimeKind.Utc);

            // RG03: coherence des horodatages
            if (at > now.AddSeconds(60) || at < now.AddHours(-48))
            {
                results.Add(R(type, false, "Horodatage invalide."));
                continue;
            }

            if (type == "start")
            {
                var lo = at.AddMilliseconds(-1);
                var hi = at.AddMilliseconds(1);
                if (await db.StudySessions.AnyAsync(s => s.UserId == UserId && s.StartedAt >= lo && s.StartedAt <= hi))
                {
                    results.Add(R(type, true));   // deja enregistre
                    continue;
                }
                if (await GetActive() is not null)
                {
                    results.Add(R(type, false, "Une seance est deja en cours."));
                    continue;
                }
                if (ev.TargetMinutes is < 1 or > 720)
                {
                    results.Add(R(type, false, "Duree cible invalide."));
                    continue;
                }
                if (ev.SubjectId is not null &&
                    !await db.Subjects.AnyAsync(s => s.Id == ev.SubjectId && s.UserId == UserId))
                {
                    results.Add(R(type, false, "Matiere introuvable."));
                    continue;
                }
                db.StudySessions.Add(new StudySession
                {
                    UserId = UserId,
                    SubjectId = ev.SubjectId,
                    TaskId = (ev.TaskId is not null && await db.StudyTasks.AnyAsync(x => x.Id == ev.TaskId && x.UserId == UserId)) ? ev.TaskId : null,
                    Mode = ev.Mode ?? SessionMode.Focus,
                    TargetMinutes = ev.TargetMinutes,
                    Status = SessionStatus.Running,
                    StartedAt = at
                });
                await db.SaveChangesAsync();
                results.Add(R(type, true));
            }
            else if (type is "pause" or "resume" or "stop")
            {
                var s = await FindByKey(ev.Key);
                if (s is null)
                {
                    results.Add(R(type, false, "Seance introuvable."));
                    continue;
                }

                if (type == "pause")
                {
                    if (s.Status != SessionStatus.Running) { results.Add(R(type, true)); continue; }
                    if (at < s.StartedAt) { results.Add(R(type, false, "Horodatage incoherent.")); continue; }
                    s.Status = SessionStatus.Paused;
                    s.PausedAt = at;
                }
                else if (type == "resume")
                {
                    if (s.Status != SessionStatus.Paused) { results.Add(R(type, true)); continue; }
                    if (at < s.PausedAt) { results.Add(R(type, false, "Horodatage incoherent.")); continue; }
                    s.PausedSeconds += (int)(at - s.PausedAt!.Value).TotalSeconds;
                    s.PausedAt = null;
                    s.Status = SessionStatus.Running;
                }
                else
                {
                    if (s.Status is SessionStatus.Completed or SessionStatus.Rejected)
                    {
                        results.Add(R(type, true));   // deja termine: pas de double comptage
                        continue;
                    }
                    var end = s.Status == SessionStatus.Paused ? s.PausedAt!.Value : at;
                    if (end < s.StartedAt) { results.Add(R(type, false, "Horodatage incoherent.")); continue; }

                    var seconds = (int)(end - s.StartedAt).TotalSeconds - s.PausedSeconds;
                    s.PausedAt = null;
                    s.EndedAt = end;
                    s.DurationSeconds = Math.Max(seconds, 0);
                    s.IsValid = seconds >= MinValidSeconds && seconds <= MaxValidSeconds;
                    s.Status = s.IsValid ? SessionStatus.Completed : SessionStatus.Rejected;
                    if (s.IsValid)
                    {
                        var user = await db.Users.FindAsync(UserId);
                        if (user is not null)
                        {
                            user.Xp += seconds / 60;
                            user.Level = 1 + user.Xp / 100;
                        }
                    }
                    lastStopped = ToDto(s);
                }
                await db.SaveChangesAsync();
                results.Add(R(type, true));
            }
            else
            {
                results.Add(R(type, false, "Evenement inconnu."));
            }
        }

        var current = await GetActive();
        return Ok(new
        {
            results,
            current = current is null ? null : ToDto(current),
            lastStopped,
            serverNow = DateTime.UtcNow
        });
    }

    private static SessionDto ToDto(StudySession s)
    {
        var now = DateTime.UtcNow;
        var elapsed = s.Status switch
        {
            SessionStatus.Running => (int)(now - s.StartedAt).TotalSeconds - s.PausedSeconds,
            SessionStatus.Paused => (int)(s.PausedAt!.Value - s.StartedAt).TotalSeconds - s.PausedSeconds,
            _ => s.DurationSeconds
        };
        return new SessionDto(s.Id, s.Mode, s.Status, s.SubjectId, s.Subject?.Name,
            s.TargetMinutes, s.StartedAt, s.PausedAt, s.EndedAt,
            Math.Max(elapsed, 0), s.PausedSeconds, s.IsValid, now, s.TaskId);
    }
}


