using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Models;

namespace StudyApi.Controllers;

public record TaskRequest(string Title, Guid? SubjectId, DateTime DueAt, int EstimatedMinutes, TaskPriority Priority);

[ApiController]
[Authorize]
[Route("api/tasks")]
public class TasksController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    private static DateTime AsUtc(DateTime d) => d.Kind switch
    {
        DateTimeKind.Utc => d,
        DateTimeKind.Local => d.ToUniversalTime(),
        _ => DateTime.SpecifyKind(d, DateTimeKind.Utc)
    };

    private static object Shape(StudyTask t, int spent) => new
    {
        id = t.Id,
        title = t.Title,
        subjectId = t.SubjectId,
        subjectName = t.Subject?.Name,
        dueAt = t.DueAt,
        estimatedMinutes = t.EstimatedMinutes,
        priority = t.Priority.ToString(),
        isDone = t.IsDone,
        completedAt = t.CompletedAt,
        spentMinutes = spent,
        isOverdue = !t.IsDone && t.DueAt < DateTime.UtcNow
    };

    private async Task<int> SpentFor(Guid taskId) =>
        await db.StudySessions
            .Where(s => s.TaskId == taskId && s.Status == SessionStatus.Completed)
            .SumAsync(s => s.DurationSeconds) / 60;

    private async Task<string?> Validate(TaskRequest req)
    {
        var title = req.Title?.Trim();
        if (string.IsNullOrEmpty(title)) return "Titre obligatoire.";
        if (title.Length > 120) return "Titre trop long (120 caracteres max).";
        if (req.EstimatedMinutes is < 1 or > 720) return "Duree estimee invalide (1 a 720 minutes).";
        if (req.SubjectId is not null &&
            !await db.Subjects.AnyAsync(s => s.Id == req.SubjectId && s.UserId == UserId))
            return "Matiere introuvable.";
        return null;
    }

    [HttpGet]
    public async Task<IActionResult> List()
    {
        var tasks = await db.StudyTasks.Include(t => t.Subject)
            .Where(t => t.UserId == UserId)
            .OrderBy(t => t.IsDone).ThenBy(t => t.DueAt)
            .ToListAsync();
        var ids = tasks.Select(t => t.Id).ToList();
        var spent = await db.StudySessions
            .Where(s => s.TaskId != null && ids.Contains(s.TaskId.Value) && s.Status == SessionStatus.Completed)
            .GroupBy(s => s.TaskId)
            .Select(g => new { Id = g.Key, Seconds = g.Sum(x => x.DurationSeconds) })
            .ToListAsync();
        var map = spent.Where(x => x.Id != null).ToDictionary(x => x.Id!.Value, x => x.Seconds / 60);
        return Ok(tasks.Select(t => Shape(t, map.GetValueOrDefault(t.Id))));
    }

    [HttpPost]
    public async Task<IActionResult> Create(TaskRequest req)
    {
        var error = await Validate(req);
        if (error is not null) return BadRequest(new { error });

        var task = new StudyTask
        {
            UserId = UserId,
            SubjectId = req.SubjectId,
            Title = req.Title.Trim(),
            DueAt = AsUtc(req.DueAt),
            EstimatedMinutes = req.EstimatedMinutes,
            Priority = req.Priority
        };
        db.StudyTasks.Add(task);
        await db.SaveChangesAsync();
        await db.Entry(task).Reference(t => t.Subject).LoadAsync();
        return Ok(Shape(task, 0));
    }

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> Update(Guid id, TaskRequest req)
    {
        var task = await db.StudyTasks.FirstOrDefaultAsync(t => t.Id == id && t.UserId == UserId);
        if (task is null) return NotFound(new { error = "Tache introuvable." });
        var error = await Validate(req);
        if (error is not null) return BadRequest(new { error });

        task.Title = req.Title.Trim();
        task.SubjectId = req.SubjectId;
        task.DueAt = AsUtc(req.DueAt);
        task.EstimatedMinutes = req.EstimatedMinutes;
        task.Priority = req.Priority;
        await db.SaveChangesAsync();
        await db.Entry(task).Reference(t => t.Subject).LoadAsync();
        return Ok(Shape(task, await SpentFor(task.Id)));
    }

    private async Task<IActionResult> SetDone(Guid id, bool done)
    {
        var task = await db.StudyTasks.Include(t => t.Subject)
            .FirstOrDefaultAsync(t => t.Id == id && t.UserId == UserId);
        if (task is null) return NotFound(new { error = "Tache introuvable." });
        task.IsDone = done;
        task.CompletedAt = done ? DateTime.UtcNow : null;
        await db.SaveChangesAsync();
        return Ok(Shape(task, await SpentFor(task.Id)));
    }

    [HttpPost("{id:guid}/complete")]
    public Task<IActionResult> Complete(Guid id) => SetDone(id, true);

    [HttpPost("{id:guid}/reopen")]
    public Task<IActionResult> Reopen(Guid id) => SetDone(id, false);

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var task = await db.StudyTasks.FirstOrDefaultAsync(t => t.Id == id && t.UserId == UserId);
        if (task is null) return NotFound(new { error = "Tache introuvable." });
        db.StudyTasks.Remove(task);
        await db.SaveChangesAsync();
        return Ok(new { status = "deleted" });
    }
}
