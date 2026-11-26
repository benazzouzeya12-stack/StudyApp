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
    public DbSet<Friendship> Friendships => Set<Friendship>();
    public DbSet<StudyTask> StudyTasks => Set<StudyTask>();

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

        b.Entity<User>().Property(u => u.StatsVisibility).HasDefaultValue("Friends");
        b.Entity<User>().Property(u => u.ShowInLeaderboard).HasDefaultValue(true);

        b.Entity<StudyTask>().Property(t => t.Priority).HasConversion<string>();
        b.Entity<StudyTask>().HasIndex(t => new { t.UserId, t.DueAt });
        b.Entity<StudyTask>().HasOne(t => t.Subject).WithMany()
            .HasForeignKey(t => t.SubjectId).OnDelete(DeleteBehavior.SetNull);
        b.Entity<StudyTask>().HasOne(t => t.User).WithMany()
            .HasForeignKey(t => t.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<StudySession>().HasOne<StudyTask>().WithMany()
            .HasForeignKey(s => s.TaskId).OnDelete(DeleteBehavior.SetNull);

        b.Entity<Friendship>().Property(f => f.Status).HasConversion<string>();
        b.Entity<Friendship>().HasIndex(f => new { f.RequesterId, f.AddresseeId }).IsUnique();
        b.Entity<Friendship>().HasOne(f => f.Requester).WithMany()
            .HasForeignKey(f => f.RequesterId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<Friendship>().HasOne(f => f.Addressee).WithMany()
            .HasForeignKey(f => f.AddresseeId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<UserAchievement>().HasKey(ua => new { ua.UserId, ua.AchievementId });
    }
}


