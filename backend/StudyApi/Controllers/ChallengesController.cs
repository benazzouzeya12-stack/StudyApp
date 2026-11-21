using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

public record CreateChallengeRequest(string Title, ChallengeType Type, int GoalMinutes,
                                     DateTime StartDate, DateTime EndDate, DateTime? JoinDeadline);
public record JoinByCodeRequest(string Code);

[ApiController]
[Authorize]
[Route("api/challenges")]
public class ChallengesController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static DateTime AsUtc(DateTime d) => d.Kind switch
    {
        DateTimeKind.Utc => d,
        DateTimeKind.Local => d.ToUniversalTime(),
        _ => DateTime.SpecifyKind(d, DateTimeKind.Utc)
    };

    private static string ChallengeStatus(Challenge ch)
    {
        var now = DateTime.UtcNow;
        return now < ch.StartDate ? "Upcoming" : now > ch.EndDate ? "Ended" : "Active";
    }

    private static string NewCode()
    {
        const string chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        return new string(Enumerable.Range(0, 6)
            .Select(_ => chars[Random.Shared.Next(chars.Length)]).ToArray());
    }

    private object Summary(Challenge ch, int count) => new
    {
        id = ch.Id,
        title = ch.Title,
        type = ch.Type.ToString(),
        goalMinutes = ch.GoalMinutes,
        startDate = ch.StartDate,
        endDate = ch.EndDate,
        joinDeadline = ch.JoinDeadline,
        code = ch.Code,
        status = ChallengeStatus(ch),
        participantsCount = count,
        isCreator = ch.CreatorId == UserId
    };

    [HttpPost]
    public async Task<IActionResult> Create(CreateChallengeRequest req)
    {
        var title = req.Title?.Trim();
        if (string.IsNullOrEmpty(title))
            return BadRequest(new { error = "Titre obligatoire." });
        if (req.GoalMinutes is < 1 or > 100000)
            return BadRequest(new { error = "Objectif invalide." });

        var start = AsUtc(req.StartDate);
        var end = AsUtc(req.EndDate);
        if (end <= start)
            return BadRequest(new { error = "La date de fin doit etre apres le debut." });
        if (end > start.AddDays(365))
            return BadRequest(new { error = "Duree maximale: 365 jours." });

        string code;
        do { code = NewCode(); } while (await db.Challenges.AnyAsync(x => x.Code == code));

        var challenge = new Challenge
        {
            CreatorId = UserId,
            Title = title,
            Type = req.Type,
            GoalMinutes = req.GoalMinutes,
            StartDate = start,
            EndDate = end,
            JoinDeadline = req.JoinDeadline is null ? end : AsUtc(req.JoinDeadline.Value),
            Code = code
        };
        challenge.Participants.Add(new ChallengeParticipant { UserId = UserId });
        db.Challenges.Add(challenge);
        await db.SaveChangesAsync();
        return Ok(Summary(challenge, 1));
    }

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var items = await db.Challenges
            .Where(x => x.Participants.Any(p => p.UserId == UserId))
            .Select(x => new { Challenge = x, Count = x.Participants.Count })
            .ToListAsync();

        return Ok(items.OrderByDescending(i => i.Challenge.CreatedAt)
                       .Select(i => Summary(i.Challenge, i.Count)));
    }

    private async Task<IActionResult> JoinChallenge(Challenge? ch)
    {
        if (ch is null) return NotFound(new { error = "Challenge introuvable." });

        var now = DateTime.UtcNow;
        if (now > ch.EndDate)
            return Conflict(new { error = "Ce challenge est termine." });
        if (ch.JoinDeadline is not null && now > ch.JoinDeadline)   // RG06
            return Conflict(new { error = "Les inscriptions sont closes." });
        if (await db.ChallengeParticipants.AnyAsync(p => p.ChallengeId == ch.Id && p.UserId == UserId))
            return Conflict(new { error = "Tu participes deja a ce challenge." });

        db.ChallengeParticipants.Add(new ChallengeParticipant { ChallengeId = ch.Id, UserId = UserId });
        await db.SaveChangesAsync();
        var count = await db.ChallengeParticipants.CountAsync(p => p.ChallengeId == ch.Id);
        return Ok(Summary(ch, count));
    }

    [HttpPost("{id:guid}/join")]
    public async Task<IActionResult> Join(Guid id) =>
        await JoinChallenge(await db.Challenges.FindAsync(id));

    [HttpPost("join-by-code")]
    public async Task<IActionResult> JoinByCode(JoinByCodeRequest req)
    {
        var code = (req.Code ?? "").Trim().ToUpperInvariant();
        return await JoinChallenge(await db.Challenges.FirstOrDefaultAsync(x => x.Code == code));
    }

    [HttpGet("{id:guid}/ranking")]
    public async Task<IActionResult> Ranking(Guid id)
    {
        var ch = await db.Challenges.FindAsync(id);
        if (ch is null) return NotFound(new { error = "Challenge introuvable." });

        var users = await db.ChallengeParticipants
            .Where(p => p.ChallengeId == id)
            .Select(p => new { p.UserId, p.User!.Username })
            .ToListAsync();
        if (!users.Any(u => u.UserId == UserId))
            return StatusCode(403, new { error = "Tu ne participes pas a ce challenge." });

        var ids = users.Select(u => u.UserId).ToList();
        var sessions = await db.StudySessions
            .Where(s => ids.Contains(s.UserId) && s.Status == SessionStatus.Completed
                        && s.StartedAt >= ch.StartDate && s.StartedAt <= ch.EndDate)
            .Select(s => new { s.UserId, s.StartedAt, s.EndedAt, s.DurationSeconds })
            .ToListAsync();

        var totalDays = Math.Max(1, (int)Math.Ceiling((ch.EndDate - ch.StartDate).TotalDays));
        var goalSeconds = ch.GoalMinutes * 60;

        var rows = users.Select(u =>
        {
            var mine = sessions.Where(s => s.UserId == u.UserId).ToList();
            var seconds = mine.Sum(s => s.DurationSeconds);
            var days = mine.GroupBy(s => s.StartedAt.Date)
                           .Count(g => g.Sum(x => x.DurationSeconds) >= goalSeconds);

            DateTime? finished = null;
            if (ch.Type == ChallengeType.SpeedRace)
            {
                var cum = 0;
                foreach (var s in mine.OrderBy(x => x.EndedAt))
                {
                    cum += s.DurationSeconds;
                    if (cum >= goalSeconds) { finished = s.EndedAt; break; }
                }
            }

            double progress = ch.Type == ChallengeType.StreakChallenge
                ? Math.Min(1.0, (double)days / totalDays)
                : Math.Min(1.0, seconds / (double)goalSeconds);

            return new { u.UserId, u.Username, seconds, days, finished, progress };
        }).ToList();

        var ordered = ch.Type switch
        {
            ChallengeType.StreakChallenge =>
                rows.OrderByDescending(r => r.days).ThenByDescending(r => r.seconds),
            ChallengeType.SpeedRace =>
                rows.OrderBy(r => r.finished == null).ThenBy(r => r.finished)
                    .ThenByDescending(r => r.seconds),
            _ => rows.OrderByDescending(r => r.seconds)
        };

        var ranking = ordered.Select((r, i) => new
        {
            rank = i + 1,
            userId = r.UserId,
            username = r.Username,
            minutes = r.seconds / 60,
            days = r.days,
            finishedAt = r.finished,
            progress = r.progress,
            isMe = r.UserId == UserId
        }).ToList();

        return Ok(new { challenge = Summary(ch, users.Count), ranking });
    }
}
