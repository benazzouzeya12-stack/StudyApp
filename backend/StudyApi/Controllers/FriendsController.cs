using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

public record InviteRequest(string Username);

[ApiController]
[Authorize]
[Route("api/friends")]
public class FriendsController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static DateTime? PeriodStart(string period, int tz)
    {
        var localNow = DateTime.UtcNow.AddMinutes(tz);
        switch (period.ToLowerInvariant())
        {
            case "weekly":
                var diff = ((int)localNow.DayOfWeek + 6) % 7;
                return DateTime.SpecifyKind(localNow.Date.AddDays(-diff).AddMinutes(-tz), DateTimeKind.Utc);
            case "monthly":
                return DateTime.SpecifyKind(new DateTime(localNow.Year, localNow.Month, 1).AddMinutes(-tz), DateTimeKind.Utc);
            case "all":
                return new DateTime(2000, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            default:
                return null;
        }
    }

    [HttpGet("search")]
    public async Task<IActionResult> Search(string q)
    {
        q = (q ?? "").Trim().ToLowerInvariant();
        if (q.Length < 2) return Ok(Array.Empty<object>());

        var users = await db.Users
            .Where(u => u.Id != UserId && u.Username.ToLower().Contains(q))
            .OrderBy(u => u.Username).Take(20)
            .Select(u => new { u.Id, u.Username, u.Level })
            .ToListAsync();
        var ids = users.Select(u => u.Id).ToList();
        var rels = await db.Friendships
            .Where(f => (f.RequesterId == UserId && ids.Contains(f.AddresseeId)) ||
                        (f.AddresseeId == UserId && ids.Contains(f.RequesterId)))
            .ToListAsync();

        return Ok(users.Select(u =>
        {
            var f = rels.FirstOrDefault(r => r.RequesterId == u.Id || r.AddresseeId == u.Id);
            var rel = f is null ? "none"
                    : f.Status == FriendStatus.Accepted ? "friend"
                    : f.RequesterId == UserId ? "sent" : "received";
            return new { id = u.Id, username = u.Username, level = u.Level, relation = rel };
        }));
    }

    [HttpPost("invite")]
    public async Task<IActionResult> Invite(InviteRequest req)
    {
        var name = (req.Username ?? "").Trim().ToLowerInvariant();
        var target = await db.Users.FirstOrDefaultAsync(u => u.Username.ToLower() == name);
        if (target is null) return NotFound(new { error = "Utilisateur introuvable." });
        if (target.Id == UserId) return BadRequest(new { error = "Tu ne peux pas t'inviter toi-meme." });

        var existing = await db.Friendships.FirstOrDefaultAsync(f =>
            (f.RequesterId == UserId && f.AddresseeId == target.Id) ||
            (f.RequesterId == target.Id && f.AddresseeId == UserId));
        if (existing is not null)
        {
            if (existing.Status == FriendStatus.Accepted)
                return Conflict(new { error = "Vous etes deja amis." });
            if (existing.RequesterId == UserId)
                return Conflict(new { error = "Invitation deja envoyee." });
            existing.Status = FriendStatus.Accepted;   // il m'avait deja invite: on accepte
            await db.SaveChangesAsync();
            return Ok(new { status = "accepted" });
        }

        db.Friendships.Add(new Friendship { RequesterId = UserId, AddresseeId = target.Id });
        await db.SaveChangesAsync();
        return Ok(new { status = "sent" });
    }

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var rows = await db.Friendships
            .Include(f => f.Requester).Include(f => f.Addressee)
            .Where(f => f.RequesterId == UserId || f.AddresseeId == UserId)
            .OrderByDescending(f => f.CreatedAt)
            .ToListAsync();

        object Map(Friendship f)
        {
            var other = f.RequesterId == UserId ? f.Addressee! : f.Requester!;
            return new { friendshipId = f.Id, userId = other.Id, username = other.Username, level = other.Level };
        }

        return Ok(new
        {
            friends = rows.Where(f => f.Status == FriendStatus.Accepted).Select(Map).ToList(),
            received = rows.Where(f => f.Status == FriendStatus.Pending && f.AddresseeId == UserId).Select(Map).ToList(),
            sent = rows.Where(f => f.Status == FriendStatus.Pending && f.RequesterId == UserId).Select(Map).ToList()
        });
    }

    [HttpPost("{id:guid}/accept")]
    public async Task<IActionResult> Accept(Guid id)
    {
        var f = await db.Friendships.FindAsync(id);
        if (f is null || f.AddresseeId != UserId || f.Status != FriendStatus.Pending)
            return NotFound(new { error = "Invitation introuvable." });
        f.Status = FriendStatus.Accepted;
        await db.SaveChangesAsync();
        return Ok(new { status = "accepted" });
    }

    [HttpPost("{id:guid}/decline")]
    public async Task<IActionResult> Decline(Guid id)
    {
        var f = await db.Friendships.FindAsync(id);
        if (f is null || f.AddresseeId != UserId || f.Status != FriendStatus.Pending)
            return NotFound(new { error = "Invitation introuvable." });
        db.Friendships.Remove(f);
        await db.SaveChangesAsync();
        return Ok(new { status = "declined" });
    }

    // supprimer un ami ou annuler une invitation envoyee
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Remove(Guid id)
    {
        var f = await db.Friendships.FindAsync(id);
        if (f is null || (f.RequesterId != UserId && f.AddresseeId != UserId))
            return NotFound(new { error = "Relation introuvable." });
        db.Friendships.Remove(f);
        await db.SaveChangesAsync();
        return Ok(new { status = "removed" });
    }

    [HttpGet("user/{userId:guid}/stats")]
    public async Task<IActionResult> UserStats(Guid userId)
    {
        var target = await db.Users.FindAsync(userId);
        if (target is null) return NotFound(new { error = "Utilisateur introuvable." });

        if (userId != UserId)
        {
            var isFriend = await db.Friendships.AnyAsync(f => f.Status == FriendStatus.Accepted &&
                ((f.RequesterId == UserId && f.AddresseeId == userId) ||
                 (f.RequesterId == userId && f.AddresseeId == UserId)));
            var vis = target.StatsVisibility;
            if (vis == "Private" || (vis == "Friends" && !isFriend))
                return StatusCode(403, new { error = "Les statistiques de cet utilisateur sont privees." });
        }

        var weekStart = DateTime.UtcNow.AddDays(-7);
        var sessions = await db.StudySessions
            .Where(s => s.UserId == userId && s.Status == SessionStatus.Completed)
            .Select(s => new { s.StartedAt, s.DurationSeconds })
            .ToListAsync();

        return Ok(new
        {
            username = target.Username,
            level = target.Level,
            xp = target.Xp,
            totalMinutes = sessions.Sum(s => s.DurationSeconds) / 60,
            weekMinutes = sessions.Where(s => s.StartedAt >= weekStart).Sum(s => s.DurationSeconds) / 60,
            sessionsCount = sessions.Count
        });
    }

    [HttpGet("leaderboard/{period}")]
    public async Task<IActionResult> Board(string period, int tzOffsetMinutes = 0)
    {
        tzOffsetMinutes = Math.Clamp(tzOffsetMinutes, -840, 840);
        var start = PeriodStart(period, tzOffsetMinutes);
        if (start is null) return BadRequest(new { error = "Periode invalide (weekly, monthly, all)." });
        var startUtc = start.Value;

        var friendIds = await db.Friendships
            .Where(f => f.Status == FriendStatus.Accepted && (f.RequesterId == UserId || f.AddresseeId == UserId))
            .Select(f => f.RequesterId == UserId ? f.AddresseeId : f.RequesterId)
            .ToListAsync();

        var users = await db.Users.Where(u => friendIds.Contains(u.Id) || u.Id == UserId).ToListAsync();
        // RG07: les amis qui gardent leurs stats privees n'apparaissent pas
        var visible = users.Where(u => u.Id == UserId || u.StatsVisibility != "Private").ToList();
        var ids = visible.Select(u => u.Id).ToList();

        var secs = await db.StudySessions
            .Where(s => ids.Contains(s.UserId) && s.Status == SessionStatus.Completed && s.StartedAt >= startUtc)
            .GroupBy(s => s.UserId)
            .Select(g => new { UserId = g.Key, Seconds = g.Sum(x => x.DurationSeconds) })
            .ToDictionaryAsync(x => x.UserId, x => x.Seconds);

        var ranking = visible
            .Select(u => new { User = u, Seconds = secs.GetValueOrDefault(u.Id) })
            .OrderByDescending(x => x.Seconds)
            .Select((x, i) => new
            {
                rank = i + 1,
                userId = x.User.Id,
                username = x.User.Username,
                level = x.User.Level,
                minutes = x.Seconds / 60,
                isMe = x.User.Id == UserId
            })
            .ToList();

        return Ok(new { period = period.ToLowerInvariant(), ranking, hiddenCount = users.Count - visible.Count });
    }
}
