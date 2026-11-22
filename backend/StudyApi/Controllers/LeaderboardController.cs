using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

[ApiController]
[Authorize]
[Route("api/leaderboard")]
public class LeaderboardController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // period: weekly | monthly | all  (RG04: seances validees de la periode)
    [HttpGet("{period}")]
    public async Task<IActionResult> Get(string period, int tzOffsetMinutes = 0)
    {
        tzOffsetMinutes = Math.Clamp(tzOffsetMinutes, -840, 840);
        var localNow = DateTime.UtcNow.AddMinutes(tzOffsetMinutes);
        DateTime startUtc;

        switch (period.ToLowerInvariant())
        {
            case "weekly":
            {
                var diff = ((int)localNow.DayOfWeek + 6) % 7;   // lundi = debut de semaine
                startUtc = DateTime.SpecifyKind(
                    localNow.Date.AddDays(-diff).AddMinutes(-tzOffsetMinutes), DateTimeKind.Utc);
                break;
            }
            case "monthly":
                startUtc = DateTime.SpecifyKind(
                    new DateTime(localNow.Year, localNow.Month, 1).AddMinutes(-tzOffsetMinutes),
                    DateTimeKind.Utc);
                break;
            case "all":
                startUtc = new DateTime(2000, 1, 1, 0, 0, 0, DateTimeKind.Utc);
                break;
            default:
                return BadRequest(new { error = "Periode invalide (weekly, monthly, all)." });
        }

        var rows = await db.StudySessions
            .Where(s => s.Status == SessionStatus.Completed && s.StartedAt >= startUtc && s.User!.ShowInLeaderboard)
            .GroupBy(s => s.UserId)
            .Select(g => new { UserId = g.Key, Seconds = g.Sum(x => x.DurationSeconds) })
            .OrderByDescending(x => x.Seconds)
            .ToListAsync();

        var topRows = rows.Take(50).ToList();
        var ids = topRows.Select(r => r.UserId).ToList();
        var users = await db.Users.Where(u => ids.Contains(u.Id)).ToDictionaryAsync(u => u.Id);

        var top = topRows.Select((r, i) => new
        {
            rank = i + 1,
            userId = r.UserId,
            username = users[r.UserId].Username,
            level = users[r.UserId].Level,
            minutes = r.Seconds / 60,
            isMe = r.UserId == UserId
        }).ToList();

        var myIndex = rows.FindIndex(r => r.UserId == UserId);
        var me = new
        {
            rank = myIndex >= 0 ? myIndex + 1 : rows.Count + 1,
            minutes = myIndex >= 0 ? rows[myIndex].Seconds / 60 : 0
        };

        return Ok(new { period = period.ToLowerInvariant(), top, me });
    }
}

