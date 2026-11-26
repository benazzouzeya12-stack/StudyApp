using StudyApi.Models;

namespace StudyApi.Dtos;

public record StartSessionRequest(SessionMode Mode, Guid? SubjectId, int? TargetMinutes, Guid? TaskId = null);

public record SessionDto(Guid Id, SessionMode Mode, SessionStatus Status,
                         Guid? SubjectId, string? SubjectName, int? TargetMinutes,
                         DateTime StartedAt, DateTime? PausedAt, DateTime? EndedAt,
                         int ElapsedSeconds, int PausedSeconds, bool IsValid,
                         DateTime ServerNow, Guid? TaskId = null);

public record CreateSubjectRequest(string Name, string? Color);
public record SubjectDto(Guid Id, string Name, string Color);

