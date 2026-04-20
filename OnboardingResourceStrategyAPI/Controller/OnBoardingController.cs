using Microsoft.AspNetCore.Mvc;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace OnboardingResourceStrategyAPI
{
    // ================= DTO CLASSES =================
     [ApiVersion("2.0")]

    public class Step1Dto
    {
        [JsonPropertyName("auth_provider")]
        public string? AuthProvider { get; set; }

        [JsonPropertyName("email")]
        public string? Email { get; set; }

        [JsonPropertyName("password")]
        public string? Password { get; set; }

        [JsonPropertyName("terms_accepted")]
        public bool TermsAccepted { get; set; }

        [JsonPropertyName("privacy_policy_version")]
        public string? PrivacyPolicyVersion { get; set; }
    }

    public class Step2Dto
    {
        [JsonPropertyName("full_name")]
        public string? FullName { get; set; }

        [JsonPropertyName("pronouns")]
        public string? Pronouns { get; set; }

        [JsonPropertyName("avatar_selection")]
        public string? AvatarSelection { get; set; }

        [JsonPropertyName("bio")]
        public string? Bio { get; set; }

        [JsonPropertyName("date_of_birth")]
        public DateTime? DateOfBirth { get; set; }
    }

    public class Step3Dto
    {
        [JsonPropertyName("industry")]
        public string? Industry { get; set; }

        [JsonPropertyName("job_title")]
        public string? JobTitle { get; set; }

        [JsonPropertyName("experience_level")]
        public string? ExperienceLevel { get; set; }

        [JsonPropertyName("organization")]
        public string? Organization { get; set; }

        [JsonPropertyName("skills")]
        public List<string>? Skills { get; set; }
    }

    public class Step4Dto
    {
        [JsonPropertyName("primary_goal")]
        public string? PrimaryGoal { get; set; }

        [JsonPropertyName("interests")]
        public List<string>? Interests { get; set; }

        [JsonPropertyName("notification_settings")]
        public NotificationSettings? NotificationSettings { get; set; }

        [JsonPropertyName("default_view")]
        public string? DefaultView { get; set; }
    }

    public class NotificationSettings
    {
        [JsonPropertyName("push")]
        public bool Push { get; set; }

        [JsonPropertyName("email")]
        public bool Email { get; set; }

        [JsonPropertyName("frequency")]
        public string? Frequency { get; set; }
    }

    public class Step5Dto
    {
        [JsonPropertyName("mfa_method")]
        public string? MfaMethod { get; set; }

        [JsonPropertyName("phone_number")]
        public string? PhoneNumber { get; set; }

        [JsonPropertyName("recovery_code_generated")]
        public bool RecoveryCodeGenerated { get; set; }

        [JsonPropertyName("identity_verified")]
        public string? IdentityVerified { get; set; }
    }

    // ================= CONTROLLER =================

    [ApiController]
    [Route("api/onboarding")]
    public class OnboardingController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly JwtService _jwtService;

        public OnboardingController(AppDbContext context, JwtService jwtService)
        {
            _context = context;
            _jwtService = jwtService;
        }

        [HttpPost("start")]
        public IActionResult Start()
        {
            var session = new OnboardingSession();

            _context.OnboardingSessions.Add(session);
            _context.SaveChanges();

            return Ok(new
            {
                sessionId = session.SessionId,
                currentStep = session.CurrentStep
            });
        }

        [HttpPatch("{id}/step/{step}")]
        public IActionResult SaveStep(string id, int step, [FromBody] JsonElement data)
        {
            var session = _context.OnboardingSessions.Find(id);

            if (session == null)
                return NotFound("Session not found");

            if (session.CurrentStep != step)
                return BadRequest($"Complete step {session.CurrentStep} first");

            try
            {
                switch (step)
                {
                    case 1:
                        var s1 = JsonSerializer.Deserialize<Step1Dto>(data);
                        if (s1 == null || string.IsNullOrEmpty(s1.Email))
                            return BadRequest("Invalid Step 1");
                        session.Step1Data = JsonSerializer.Serialize(s1);
                        break;

                    case 2:
                        var s2 = JsonSerializer.Deserialize<Step2Dto>(data);
                        if (s2 == null || string.IsNullOrEmpty(s2.FullName))
                            return BadRequest("Invalid Step 2");
                        session.Step2Data = JsonSerializer.Serialize(s2);
                        break;

                    case 3:
                        var s3 = JsonSerializer.Deserialize<Step3Dto>(data);
                        if (s3 == null || string.IsNullOrEmpty(s3.JobTitle))
                            return BadRequest("Invalid Step 3");
                        session.Step3Data = JsonSerializer.Serialize(s3);
                        break;

                    case 4:
                        var s4 = JsonSerializer.Deserialize<Step4Dto>(data);
                        if (s4 == null || string.IsNullOrEmpty(s4.PrimaryGoal))
                            return BadRequest("Invalid Step 4");
                        session.Step4Data = JsonSerializer.Serialize(s4);
                        break;

                    case 5:
                        var s5 = JsonSerializer.Deserialize<Step5Dto>(data);
                        if (s5 == null || string.IsNullOrEmpty(s5.MfaMethod))
                            return BadRequest("Invalid Step 5");
                        session.Step5Data = JsonSerializer.Serialize(s5);
                        break;

                    default:
                        return BadRequest("Invalid step");
                }
            }
            catch
            {
                return BadRequest("Invalid JSON");
            }

            session.CurrentStep++;
            session.UpdatedAt = DateTime.UtcNow;

            _context.SaveChanges();

            return Ok(new
            {
                nextStep = session.CurrentStep,
                progress = ((session.CurrentStep - 1) * 100) / session.TotalSteps
            });
        }

        [HttpGet("users")]
        public IActionResult GetUsers()
        {
            var users = _context.Users.ToList();
            return Ok(users);
        }
        [HttpPost("{id}/complete")]
public IActionResult Complete(string id)
{
    var session = _context.OnboardingSessions.Find(id);

    if (session == null)
        return NotFound("Session not found");

    // ✅ Check all steps completed
    if (session.Step1Data == null ||
        session.Step2Data == null ||
        session.Step3Data == null ||
        session.Step4Data == null ||
        session.Step5Data == null)
    {
        return BadRequest("All steps required");
    }

    try
    {
        // ✅ Deserialize all steps
        var step1 = JsonSerializer.Deserialize<Step1Dto>(session.Step1Data);
        var step2 = JsonSerializer.Deserialize<Step2Dto>(session.Step2Data);
        var step3 = JsonSerializer.Deserialize<Step3Dto>(session.Step3Data);
        var step4 = JsonSerializer.Deserialize<Step4Dto>(session.Step4Data);
        var step5 = JsonSerializer.Deserialize<Step5Dto>(session.Step5Data);

        // ❌ Extra safety check
        if (step1 == null || step2 == null || step3 == null || step4 == null || step5 == null)
            return BadRequest("Invalid stored data");

        // ✅ Map to User table
        var user = new User
        {
            Email = step1.Email,
            Password = step1.Password,

            FullName = step2.FullName,
            Pronouns = step2.Pronouns,
            DateOfBirth = step2.DateOfBirth,

            Industry = step3.Industry,
            JobTitle = step3.JobTitle,

            PrimaryGoal = step4.PrimaryGoal,

            PhoneNumber = step5.PhoneNumber
        };

        // ✅ Save user
        _context.Users.Add(user);
        _context.SaveChanges();

        // ✅ Generate JWT token
        var token = _jwtService.GenerateToken(user);

        // ✅ Remove onboarding session (cleanup)
        _context.OnboardingSessions.Remove(session);
        _context.SaveChanges();

        return Ok(new
        {
            message = "User created successfully",
            userId = user.Id,
            token = token
        });
    }
    catch (Exception ex)
    {
        return BadRequest($"Error while completing onboarding: {ex.Message}");
    }
}
    }
}