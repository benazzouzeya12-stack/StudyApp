namespace StudyApi.Dtos;

public record RegisterRequest(string FirstName, string LastName, string Username,
                              string Email, string Password, string? Country);
public record LoginRequest(string Email, string Password);
public record UpdateProfileRequest(string? FirstName, string? LastName,
                                   string? Country, string? ProfilePhotoUrl);
public record UserDto(Guid Id, string FirstName, string LastName, string Username,
                      string Email, string? Country, string? ProfilePhotoUrl, int Xp, int Level);
public record AuthResponse(string Token, UserDto User);
