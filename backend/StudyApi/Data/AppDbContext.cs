using Microsoft.EntityFrameworkCore;
using StudyApi.Models;

namespace StudyApi.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<Subject> Subjects => Set<Subject>();
    public DbSet<StudySession> StudySessions => Set<StudySession>();
    public DbSet<Challenge> Challenges => Set<Challenge>();
    public DbSet<ChallengeParticipant> ChallengeParticipants => Set<ChallengeParticipant>();
    public DbSet<Achievement> Achievements => Set<Achievement>();
    public DbSet<UserAchievement> UserAchievements => Set<UserAchievement>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<User>().HasIndex(u => u.Email).IsUnique();
        b.Entity<User>().HasIndex(u => u.Username).IsUnique();

        b.Entity<StudySession>().Property(s => s.Mode).HasConversion<string>();
        b.Entity<StudySession>().Property(s => s.Status).HasConversion<string>();
        b.Entity<StudySession>().HasIndex(s => new { s.UserId, s.StartedAt });
        b.Entity<StudySession>()
            .HasOne(s => s.Subject).WithMany()
            .HasForeignKey(s => s.SubjectId)
            .OnDelete(DeleteBehavior.SetNull);

        b.Entity<Challenge>().Property(c => c.Type).HasConversion<string>();
        b.Entity<Challenge>().HasIndex(c => c.Code).IsUnique();

        b.Entity<ChallengeParticipant>()
            .HasIndex(p => new { p.ChallengeId, p.UserId }).IsUnique();

        b.Entity<Achievement>().HasIndex(a => a.Code).IsUnique();
        b.Entity<UserAchievement>().HasKey(ua => new { ua.UserId, ua.AchievementId });
    }
}
