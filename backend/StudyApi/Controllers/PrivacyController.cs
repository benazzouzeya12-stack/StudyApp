using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

public record PrivacyRequest(string? StatsVisibility, bool? ShowInLeaderboard);

// RG07: l'utilisateur choisit ce qui est visible
[ApiController]
[Authorize]
[Route("api/users/privacy")]
public class PrivacyController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    private static readonly string[] Allowed = { "Private", "Friends", "Public" };

    [HttpGet]
    public async Task<IActionResult> Get()
    {
        var u = await db.Users.FindAsync(UserId);
        if (u is null) return NotFound();
        return Ok(new { statsVisibility = u.StatsVisibility, showInLeaderboard = u.ShowInLeaderboard });
    }

    [HttpPut]
    public async Task<IActionResult> Put(PrivacyRequest req)
    {
        var u = await db.Users.FindAsync(UserId);
        if (u is null) return NotFound();
        if (req.StatsVisibility is not null)
        {
            if (!Allowed.Contains(req.StatsVisibility))
                return BadRequest(new { error = "Valeur invalide (Private, Friends, Public)." });
            u.StatsVisibility = req.StatsVisibility;
        }
        if (req.ShowInLeaderboard is not null) u.ShowInLeaderboard = req.ShowInLeaderboard.Value;
        await db.SaveChangesAsync();
        return Ok(new { statsVisibility = u.StatsVisibility, showInLeaderboard = u.ShowInLeaderboard });
    }
}
