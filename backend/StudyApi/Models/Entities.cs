namespace StudyApi.Models;

public enum SessionMode { Focus, Pomodoro, Stopwatch }
public enum SessionStatus { Running, Paused, Completed, Rejected }
public enum ChallengeType { TimeGoal, SpeedRace, RankingBattle, StreakChallenge }

public class User
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Username { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string? Country { get; set; }
    public string? ProfilePhotoUrl { get; set; }
    public int Xp { get; set; }
    public int Level { get; set; } = 1;
    public string StatsVisibility { get; set; } = "Friends";
    public bool ShowInLeaderboard { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public List<StudySession> Sessions { get; set; } = new();
    public List<Subject> Subjects { get; set; } = new();
    public List<ChallengeParticipant> Participations { get; set; } = new();
    public List<UserAchievement> Achievements { get; set; } = new();
}

public class Subject
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Color { get; set; } = "#4F46E5";
}

public class StudySession
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public Guid? SubjectId { get; set; }
    public Subject? Subject { get; set; }

    public SessionMode Mode { get; set; }
    public SessionStatus Status { get; set; } = SessionStatus.Running;
    public int? TargetMinutes { get; set; }

    public DateTime StartedAt { get; set; } = DateTime.UtcNow;
    public DateTime? PausedAt { get; set; }
    public DateTime? EndedAt { get; set; }
    public int PausedSeconds { get; set; }
    public int DurationSeconds { get; set; }
    public bool IsValid { get; set; }
    public Guid? TaskId { get; set; }
}

public class Challenge
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid CreatorId { get; set; }
    public User? Creator { get; set; }
    public string Title { get; set; } = string.Empty;
    public ChallengeType Type { get; set; }
    public int GoalMinutes { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public DateTime? JoinDeadline { get; set; }
    public string Code { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public List<ChallengeParticipant> Participants { get; set; } = new();
}

public class ChallengeParticipant
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ChallengeId { get; set; }
    public Challenge? Challenge { get; set; }
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public DateTime JoinedAt { get; set; } = DateTime.UtcNow;
    public int ProgressMinutes { get; set; }
}

public class Achievement
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Code { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int XpReward { get; set; }
    public int RequiredValue { get; set; }
}

public class UserAchievement
{
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public Guid AchievementId { get; set; }
    public Achievement? Achievement { get; set; }
    public DateTime EarnedAt { get; set; } = DateTime.UtcNow;
}


public enum FriendStatus { Pending, Accepted }

public class Friendship
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid RequesterId { get; set; }
    public User? Requester { get; set; }
    public Guid AddresseeId { get; set; }
    public User? Addressee { get; set; }
    public FriendStatus Status { get; set; } = FriendStatus.Pending;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}


public enum TaskPriority { Low, Medium, High }

public class StudyTask
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public Guid? SubjectId { get; set; }
    public Subject? Subject { get; set; }
    public string Title { get; set; } = string.Empty;
    public DateTime DueAt { get; set; }
    public int EstimatedMinutes { get; set; } = 30;
    public TaskPriority Priority { get; set; } = TaskPriority.Medium;
    public bool IsDone { get; set; }
    public DateTime? CompletedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public class StudyRoom
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public bool IsPublic { get; set; }
    public Guid OwnerId { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public List<RoomParticipant> Participants { get; set; } = new();
}

public class RoomParticipant
{
    public Guid RoomId { get; set; }
    public StudyRoom? Room { get; set; }
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public DateTime JoinedAt { get; set; } = DateTime.UtcNow;
}

public class RoomMessage
{
    public long Id { get; set; }
    public Guid RoomId { get; set; }
    public StudyRoom? Room { get; set; }
    public Guid UserId { get; set; }
    public User? User { get; set; }
    public string Text { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
