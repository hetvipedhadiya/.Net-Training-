using System.ComponentModel.DataAnnotations;

public class OnboardingSession
{
    [Key]
    public string SessionId { get; set; } = Guid.NewGuid().ToString();

    public int CurrentStep { get; set; } = 1;
    public int TotalSteps { get; set; } = 5;
    public bool IsCompleted { get; set; } = false;

    public string? Step1Data { get; set; }
    public string? Step2Data { get; set; }
    public string? Step3Data { get; set; }
    public string? Step4Data { get; set; }
    public string? Step5Data { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    public DateTime ExpiresAt { get; set; } = DateTime.UtcNow.AddDays(7);
}