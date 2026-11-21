using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

[ApiController]
[Authorize]
[Route("api/statistics")]
public class StatisticsController(AppDbContext db) : ControllerBase
{
    // RG05: seuil minimum de temps d'etude pour maintenir une serie
    private const int MinStreakSeconds = 60;

    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet("dashboard")]
    public async Task<IActionResult> Dashboard(int tzOffsetMinutes = 0)
    {
        tzOffsetMinutes = Math.Clamp(tzOffsetMinutes, -840, 840);

        var raw = await db.StudySessions
            .Where(s => s.UserId == UserId && s.Status == SessionStatus.Completed)
            .Select(s => new
            {
                s.StartedAt,
                s.DurationSeconds,
                Subject = s.Subject != null ? s.Subject.Name : null
            })
            .ToListAsync();

        // jour local de l'utilisateur (fuseau horaire pris en compte)
        var items = raw.Select(s => new
        {
            Day = s.StartedAt.AddMinutes(tzOffsetMinutes).Date,
            s.DurationSeconds,
            Subject = s.Subject ?? "Sans matiere"
        }).ToList();

        var today = DateTime.UtcNow.AddMinutes(tzOffsetMinutes).Date;
        var byDay = items.GroupBy(i => i.Day)
                         .ToDictionary(g => g.Key, g => g.Sum(x => x.DurationSeconds));

        var total = items.Sum(i => i.DurationSeconds);
        var count = items.Count;

        // serie de jours consecutifs
        var streak = 0;
        var d = today;
        if (!byDay.TryGetValue(d, out var tv) || tv < MinStreakSeconds)
            d = d.AddDays(-1);
        while (byDay.TryGetValue(d, out var v) && v >= MinStreakSeconds)
        {
            streak++;
            d = d.AddDays(-1);
        }

        var last7 = Enumerable.Range(0, 7)
            .Select(i => today.AddDays(i - 6))
            .Select(day => new
            {
                date = day.ToString("yyyy-MM-dd"),
                seconds = byDay.GetValueOrDefault(day)
            })
            .ToList();

        var bySubject = items.GroupBy(i => i.Subject)
            .Select(g => new { name = g.Key, seconds = g.Sum(x => x.DurationSeconds) })
            .OrderByDescending(x => x.seconds)
            .ToList();

        return Ok(new
        {
            totalSeconds = total,
            sessionsCount = count,
            averageSeconds = count > 0 ? total / count : 0,
            todaySeconds = byDay.GetValueOrDefault(today),
            weekSeconds = last7.Sum(x => x.seconds),
            monthSeconds = items.Where(i => i.Day.Year == today.Year && i.Day.Month == today.Month)
                                .Sum(i => i.DurationSeconds),
            streakDays = streak,
            last7Days = last7,
            bySubject
        });
    }
}
