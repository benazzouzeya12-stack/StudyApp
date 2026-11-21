using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using StudyApi.Data;
using StudyApi.Dtos;
using StudyApi.Models;
using StudyApi.Services;

namespace StudyApi.Controllers;

[ApiController]
[Route("api/auth")]
public class AuthController(AppDbContext db, TokenService tokens) : ControllerBase
{
    [HttpPost("register")]
    public async Task<IActionResult> Register(RegisterRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Email) || string.IsNullOrWhiteSpace(req.Username))
            return BadRequest(new { error = "Email et pseudonyme obligatoires." });
        if (req.Password is null || req.Password.Length < 6)
            return BadRequest(new { error = "Mot de passe: 6 caracteres minimum." });

        var email = req.Email.Trim().ToLowerInvariant();
        var username = req.Username.Trim();

        if (await db.Users.AnyAsync(u => u.Email == email))
            return Conflict(new { error = "Cet email est deja utilise." });
        if (await db.Users.AnyAsync(u => u.Username == username))
            return Conflict(new { error = "Ce pseudonyme est deja utilise." });

        var user = new User
        {
            FirstName = req.FirstName.Trim(),
            LastName = req.LastName.Trim(),
            Username = username,
            Email = email,
            Country = req.Country,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(req.Password)
        };
        db.Users.Add(user);
        await db.SaveChangesAsync();

        return Ok(new AuthResponse(tokens.CreateToken(user), ToDto(user)));
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login(LoginRequest req)
    {
        var email = req.Email.Trim().ToLowerInvariant();
        var user = await db.Users.FirstOrDefaultAsync(u => u.Email == email);

        if (user is null || !BCrypt.Net.BCrypt.Verify(req.Password, user.PasswordHash))
            return Unauthorized(new { error = "Email ou mot de passe incorrect." });

        return Ok(new AuthResponse(tokens.CreateToken(user), ToDto(user)));
    }

    internal static UserDto ToDto(User u) =>
        new(u.Id, u.FirstName, u.LastName, u.Username, u.Email,
            u.Country, u.ProfilePhotoUrl, u.Xp, u.Level);
}
