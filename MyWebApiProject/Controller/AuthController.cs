using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using MyWebApiProject.Models;

namespace MyWebApiProject
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {
        // Temporary in-memory user (for testing only)
        public static User? user = new User();

        private readonly IConfiguration configuration;

        public AuthController(IConfiguration configuration)
        {
            this.configuration = configuration;
        }

        // ================= REGISTER =================
        [HttpPost("register")]
        public ActionResult<User?> Register(UserDto request)
        {
            if (request.Password == null || request.UserName == null)
                return BadRequest("Username or Password is null");

            user = new User(); // reset user

            user.UserName = request.UserName;
            user.PasswordHash = new PasswordHasher<User>()
                .HashPassword(user, request.Password);

            return Ok(user);
        }

        // ================= LOGIN =================
        [HttpPost("login")]
public ActionResult<TokenResponseDto> Login(UserDto request)
{
    if (request.Password == null || request.UserName == null)
        return BadRequest("Username or Password is null");

    if (user == null || user.UserName != request.UserName)
        return BadRequest("User not found");

    if (new PasswordHasher<User>().VerifyHashedPassword(
        user, user.PasswordHash, request.Password)
        == PasswordVerificationResult.Failed)
        return BadRequest("Invalid Password");

    string accessToken = createToken(user);
    string refreshToken = GenerateRefreshToken();

    user.RefreshToken = refreshToken;
    user.RefreshTokenExpiryTime = DateTime.Now.AddMinutes(20);

    return Ok(new TokenResponseDto
    {
        AccessToken = accessToken,
        RefreshToken = refreshToken
    });
}

[HttpPost("refresh-token")]
public ActionResult<TokenResponseDto> RefreshToken(TokenResponseDto request)
{
    if (user == null)
        return BadRequest("User not found");

    if (user.RefreshToken != request.RefreshToken ||
        user.RefreshTokenExpiryTime <= DateTime.Now)
    {
        return BadRequest("Invalid Refresh Token");
    }

    string newAccessToken = createToken(user);
    string newRefreshToken = GenerateRefreshToken();

    user.RefreshToken = newRefreshToken;
    user.RefreshTokenExpiryTime = DateTime.Now.AddMinutes(20);

    return Ok(new TokenResponseDto
    {
        AccessToken = newAccessToken,
        RefreshToken = newRefreshToken
    });
}

        // ================= JWT TOKEN =================
        private string createToken(User user)
        {
            var claims = new List<Claim>
            {
                new Claim(ClaimTypes.Name, user.UserName!)
            };

            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(configuration["JwtConfig:Key"]!)
            );

            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha512);

            var token = new JwtSecurityToken(
                issuer: configuration["JwtConfig:Issuer"],
                audience: configuration["JwtConfig:Audience"],
                claims: claims,
                expires: DateTime.Now.AddDays(1),
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        private string GenerateRefreshToken()
{
    var randomBytes = new byte[64];
    using (var rng = System.Security.Cryptography.RandomNumberGenerator.Create())
    {
        rng.GetBytes(randomBytes);
        return Convert.ToBase64String(randomBytes);
    }
}
    }
}