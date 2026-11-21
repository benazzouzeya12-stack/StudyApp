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
[Route("api/subjects")]
public class SubjectsController(AppDbContext db) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<IActionResult> List() =>
        Ok(await db.Subjects.Where(s => s.UserId == UserId)
            .OrderBy(s => s.Name)
            .Select(s => new SubjectDto(s.Id, s.Name, s.Color))
            .ToListAsync());

    [HttpPost]
    public async Task<IActionResult> Create(CreateSubjectRequest req)
    {
        var name = req.Name?.Trim();
        if (string.IsNullOrEmpty(name))
            return BadRequest(new { error = "Nom obligatoire." });
        if (await db.Subjects.AnyAsync(s => s.UserId == UserId && s.Name == name))
            return Conflict(new { error = "Cette matiere existe deja." });

        var subject = new Subject
        {
            UserId = UserId,
            Name = name,
            Color = string.IsNullOrWhiteSpace(req.Color) ? "#4F46E5" : req.Color
        };
        db.Subjects.Add(subject);
        await db.SaveChangesAsync();
        return Ok(new SubjectDto(subject.Id, subject.Name, subject.Color));
    }
}
