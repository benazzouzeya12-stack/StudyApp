using StudyApi.Models;

namespace StudyApi.Dtos;

public record SyncEvent(string Type, DateTime At, string? Key, SessionMode? Mode,
                        Guid? SubjectId, int? TargetMinutes, Guid? TaskId = null);
public record SyncRequest(List<SyncEvent> Events);

