using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

public record CreateRoomRequest(string Name, bool IsPublic);
public record JoinRoomByCodeRequest(string Code);
public record RoomMessageRequest(string Text);

[ApiController]
[Authorize]
[Route("api/rooms")]
public class RoomsController(AppDbContext db) : ControllerBase
{
    private const int MaxParticipants = 30;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static string NewCode()
    {
        const string chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        return new string(Enumerable.Range(0, 6)
            .Select(_ => chars[Random.Shared.Next(chars.Length)]).ToArray());
    }

    private object Summary(StudyRoom r, int count, bool member) => new
    {
        id = r.Id,
        name = r.Name,
        code = member ? r.Code : null,
        isPublic = r.IsPublic,
        participantsCount = count,
        isOwner = r.OwnerId == UserId,
        isMember = member
    };

    private Task<bool> IsMember(Guid roomId) =>
        db.RoomParticipants.AnyAsync(p => p.RoomId == roomId && p.UserId == UserId);

    private static int Live(StudySession s, DateTime now)
    {
        var end = s.Status == SessionStatus.Paused ? (s.PausedAt ?? now) : now;
        return Math.Max(0, (int)(end - s.StartedAt).TotalSeconds - s.PausedSeconds);
    }

    [HttpPost]
    public async Task<IActionResult> Create(CreateRoomRequest req)
    {
        var name = req.Name?.Trim();
        if (string.IsNullOrEmpty(name) || name.Length > 60)
            return BadRequest(new { error = "Nom obligatoire (60 caracteres max)." });

        string code;
        do { code = NewCode(); } while (await db.StudyRooms.AnyAsync(x => x.Code == code));

        var room = new StudyRoom { Name = name, Code = code, IsPublic = req.IsPublic, OwnerId = UserId };
        room.Participants.Add(new RoomParticipant { UserId = UserId });
        db.StudyRooms.Add(room);
        await db.SaveChangesAsync();
        return Ok(Summary(room, 1, true));
    }

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var mine = await db.StudyRooms
            .Where(r => r.Participants.Any(p => p.UserId == UserId))
            .OrderByDescending(r => r.CreatedAt)
            .Select(r => new { Room = r, Count = r.Participants.Count })
            .ToListAsync();
        var pub = await db.StudyRooms
            .Where(r => r.IsPublic && !r.Participants.Any(p => p.UserId == UserId))
            .OrderByDescending(r => r.Participants.Count)
            .Take(30)
            .Select(r => new { Room = r, Count = r.Participants.Count })
            .ToListAsync();

        return Ok(new
        {
            mine = mine.Select(x => Summary(x.Room, x.Count, true)),
            publicRooms = pub.Select(x => Summary(x.Room, x.Count, false))
        });
    }

    private async Task<IActionResult> JoinRoom(StudyRoom? room)
    {
        if (room is null) return NotFound(new { error = "Salle introuvable." });
        if (await IsMember(room.Id)) return Conflict(new { error = "Tu es deja dans cette salle." });
        var count = await db.RoomParticipants.CountAsync(p => p.RoomId == room.Id);
        if (count >= MaxParticipants) return Conflict(new { error = "Salle pleine." });

        db.RoomParticipants.Add(new RoomParticipant { RoomId = room.Id, UserId = UserId });
        await db.SaveChangesAsync();
        return Ok(Summary(room, count + 1, true));
    }

    [HttpPost("{id:guid}/join")]
    public async Task<IActionResult> Join(Guid id)
    {
        var room = await db.StudyRooms.FindAsync(id);
        if (room is not null && !room.IsPublic)
            return StatusCode(403, new { error = "Salle privee: utilise le code." });
        return await JoinRoom(room);
    }

    [HttpPost("join-by-code")]
    public async Task<IActionResult> JoinByCode(JoinRoomByCodeRequest req)
    {
        var code = (req.Code ?? "").Trim().ToUpperInvariant();
        return await JoinRoom(await db.StudyRooms.FirstOrDefaultAsync(r => r.Code == code));
    }

    [HttpPost("{id:guid}/leave")]
    public async Task<IActionResult> Leave(Guid id)
    {
        var room = await db.StudyRooms.FindAsync(id);
        var me = await db.RoomParticipants.FirstOrDefaultAsync(p => p.RoomId == id && p.UserId == UserId);
        if (room is null || me is null) return NotFound(new { error = "Tu n'es pas dans cette salle." });

        db.RoomParticipants.Remove(me);
        await db.SaveChangesAsync();

        var next = await db.RoomParticipants.Where(p => p.RoomId == id)
            .OrderBy(p => p.JoinedAt).FirstOrDefaultAsync();
        if (next is null) db.StudyRooms.Remove(room);          // salle vide: supprimee
        else if (room.OwnerId == UserId) room.OwnerId = next.UserId;
        await db.SaveChangesAsync();
        return Ok(new { status = "left" });
    }

    [HttpGet("{id:guid}")]
    public async Task<IActionResult> Details(Guid id, int tzOffsetMinutes = 0)
    {
        var room = await db.StudyRooms.FindAsync(id);
        if (room is null) return NotFound(new { error = "Salle introuvable." });
        if (!await IsMember(id)) return StatusCode(403, new { error = "Tu n'es pas dans cette salle." });

        tzOffsetMinutes = Math.Clamp(tzOffsetMinutes, -840, 840);
        var now = DateTime.UtcNow;
        var dayStart = DateTime.SpecifyKind(
            now.AddMinutes(tzOffsetMinutes).Date.AddMinutes(-tzOffsetMinutes), DateTimeKind.Utc);

        var parts = await db.RoomParticipants.Include(p => p.User)
            .Where(p => p.RoomId == id).ToListAsync();
        var ids = parts.Select(p => p.UserId).ToList();

        var done = await db.StudySessions
            .Where(s => ids.Contains(s.UserId) && s.Status == SessionStatus.Completed && s.StartedAt >= dayStart)
            .GroupBy(s => s.UserId)
            .Select(g => new { UserId = g.Key, Seconds = g.Sum(x => x.DurationSeconds) })
            .ToDictionaryAsync(x => x.UserId, x => x.Seconds);

        var activeList = await db.StudySessions.Include(s => s.Subject)
            .Where(s => ids.Contains(s.UserId) &&
                        (s.Status == SessionStatus.Running || s.Status == SessionStatus.Paused))
            .ToListAsync();
        var active = activeList.GroupBy(s => s.UserId).ToDictionary(g => g.Key, g => g.First());

        var participants = parts.Select(p =>
        {
            active.TryGetValue(p.UserId, out var s);
            var seconds = done.GetValueOrDefault(p.UserId) + (s is null ? 0 : Live(s, now));
            var status = s is null ? "Offline" : (s.Status == SessionStatus.Paused ? "Paused" : "Studying");
            return new
            {
                userId = p.UserId,
                username = p.User!.Username,
                level = p.User.Level,
                status,
                subjectName = s?.Subject?.Name,
                todayMinutes = seconds / 60,
                isMe = p.UserId == UserId,
                isOwner = p.UserId == room.OwnerId
            };
        })
        .OrderBy(x => x.status == "Studying" ? 0 : (x.status == "Paused" ? 1 : 2))
        .ThenBy(x => x.username)
        .ToList();

        return Ok(new { room = Summary(room, parts.Count, true), participants });
    }

    [HttpGet("{id:guid}/messages")]
    public async Task<IActionResult> Messages(Guid id, long afterId = 0)
    {
        if (!await IsMember(id)) return StatusCode(403, new { error = "Tu n'es pas dans cette salle." });

        List<RoomMessage> msgs;
        if (afterId <= 0)
        {
            msgs = await db.RoomMessages.Include(m => m.User)
                .Where(m => m.RoomId == id).OrderByDescending(m => m.Id).Take(100).ToListAsync();
            msgs.Reverse();
        }
        else
        {
            msgs = await db.RoomMessages.Include(m => m.User)
                .Where(m => m.RoomId == id && m.Id > afterId).OrderBy(m => m.Id).Take(200).ToListAsync();
        }

        return Ok(msgs.Select(m => new
        {
            id = m.Id,
            userId = m.UserId,
            username = m.User!.Username,
            text = m.Text,
            createdAt = m.CreatedAt,
            isMe = m.UserId == UserId
        }));
    }

    [HttpPost("{id:guid}/messages")]
    public async Task<IActionResult> Send(Guid id, RoomMessageRequest req)
    {
        if (!await IsMember(id)) return StatusCode(403, new { error = "Tu n'es pas dans cette salle." });

        var text = req.Text?.Trim();
        if (string.IsNullOrEmpty(text)) return BadRequest(new { error = "Message vide." });
        if (text.Length > 500) return BadRequest(new { error = "Message trop long (500 caracteres max)." });

        var since = DateTime.UtcNow.AddSeconds(-10);
        if (await db.RoomMessages.CountAsync(m => m.UserId == UserId && m.CreatedAt > since) >= 8)
            return StatusCode(429, new { error = "Trop de messages, ralentis un peu." });

        var msg = new RoomMessage { RoomId = id, UserId = UserId, Text = text };
        db.RoomMessages.Add(msg);
        await db.SaveChangesAsync();
        return Ok(new { id = msg.Id, text = msg.Text, createdAt = msg.CreatedAt });
    }
}
