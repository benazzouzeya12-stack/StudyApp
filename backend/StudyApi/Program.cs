using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using StudyApi.Data;
using StudyApi.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("Default")));

builder.Services.AddScoped<TokenService>();

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o =>
    {
        o.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!))
        };
    });
builder.Services.AddAuthorization();

builder.Services.AddControllers().AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter()));
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddCors(o => o.AddDefaultPolicy(p => p.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    var seedDb = scope.ServiceProvider.GetRequiredService<StudyApi.Data.AppDbContext>();
    seedDb.Database.Migrate();
    if (!seedDb.Achievements.Any())
    {
        seedDb.Achievements.AddRange(
            new StudyApi.Models.Achievement { Code = "FIRST_STEP", Name = "First Step", Description = "Termine ta premiere seance", XpReward = 10, RequiredValue = 1 },
            new StudyApi.Models.Achievement { Code = "FOCUS_MASTER", Name = "Focus Master", Description = "Etudie 10 heures au total", XpReward = 50, RequiredValue = 600 },
            new StudyApi.Models.Achievement { Code = "NIGHT_OWL", Name = "Night Owl", Description = "5 seances de nuit (22h-5h)", XpReward = 30, RequiredValue = 5 },
            new StudyApi.Models.Achievement { Code = "CONSISTENCY", Name = "Consistency", Description = "7 jours consecutifs d'etude", XpReward = 40, RequiredValue = 7 },
            new StudyApi.Models.Achievement { Code = "STUDY_CHAMPION", Name = "Study Champion", Description = "Etudie 100 heures au total", XpReward = 200, RequiredValue = 6000 });
        seedDb.SaveChanges();
    }
}

app.UseSwagger();
app.UseSwaggerUI();

app.UseCors();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.Run();




