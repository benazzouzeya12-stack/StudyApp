using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

[ApiController]
[Authorize]
[Route("api/achievements")]
public class AchievementsController(AppDbContext db) : ControllerBase
{
    private const int MinStreakSeconds = 60;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // valeur actuelle de l'utilisateur pour chaque code de badge
    private async Task<Dictionary<string, int>> Metrics(int tz)
    {
        tz = Math.Clamp(tz, -840, 840);
        var raw = await db.StudySessions
            .Where(s => s.UserId == UserId && s.Status == SessionStatus.Completed)
            .Select(s => new { s.StartedAt, s.DurationSeconds })
            .ToListAsync();

        var local = raw.Select(s => new { Start = s.StartedAt.AddMinutes(tz), s.DurationSeconds }).ToList();
        var byDay = local.GroupBy(x => x.Start.Date)
                         .ToDictionary(g => g.Key, g => g.Sum(x => x.DurationSeconds));

        var today = DateTime.UtcNow.AddMinutes(tz).Date;
        var streak = 0;
        var d = today;
        if (!byDay.TryGetValue(d, out var tv) || tv < MinStreakSeconds)
            d = d.AddDays(-1);
        while (byDay.TryGetValue(d, out var v) && v >= MinStreakSeconds)
        {
            streak++;
            d = d.AddDays(-1);
        }

        var minutes = local.Sum(x => x.DurationSeconds) / 60;
        return new Dictionary<string, int>
        {
            ["FIRST_STEP"] = local.Count,
            ["FOCUS_MASTER"] = minutes,
            ["NIGHT_OWL"] = local.Count(x => x.Start.Hour >= 22 || x.Start.Hour < 5),
            ["CONSISTENCY"] = streak,
            ["STUDY_CHAMPION"] = minutes
        };
    }

    [HttpGet]
    public async Task<IActionResult> List(int tzOffsetMinutes = 0)
    {
        var m = await Metrics(tzOffsetMinutes);
        var earned = await db.UserAchievements
            .Where(u => u.UserId == UserId)
            .ToDictionaryAsync(u => u.AchievementId, u => u.EarnedAt);
        var all = await db.Achievements.OrderBy(a => a.XpReward).ToListAsync();

        return Ok(all.Select(a => new
        {
            id = a.Id,
            code = a.Code,
            name = a.Name,
            description = a.Description,
            xpReward = a.XpReward,
            requiredValue = a.RequiredValue,
            current = m.GetValueOrDefault(a.Code),
            earned = earned.ContainsKey(a.Id),
            earnedAt = earned.TryGetValue(a.Id, out var at) ? (DateTime?)at : null
        }));
    }

    // Attribue automatiquement les nouveaux badges (idempotent)
    [HttpPost("check")]
    public async Task<IActionResult> Check(int tzOffsetMinutes = 0)
    {
        var m = await Metrics(tzOffsetMinutes);
        var earnedIds = await db.UserAchievements
            .Where(u => u.UserId == UserId)
            .Select(u => u.AchievementId)
            .ToListAsync();
        var candidates = await db.Achievements.Where(a => !earnedIds.Contains(a.Id)).ToListAsync();
        var user = await db.Users.FindAsync(UserId);

        var granted = new List<object>();
        foreach (var a in candidates)
        {
            if (m.TryGetValue(a.Code, out var value) && value >= a.RequiredValue)
            {
                db.UserAchievements.Add(new UserAchievement { UserId = UserId, AchievementId = a.Id });
                if (user is not null)
                {
                    user.Xp += a.XpReward;
                    user.Level = 1 + user.Xp / 100;
                }
                granted.Add(new { a.Code, a.Name, a.Description, a.XpReward });
            }
        }
        if (granted.Count > 0) await db.SaveChangesAsync();
        return Ok(granted);
    }
}
