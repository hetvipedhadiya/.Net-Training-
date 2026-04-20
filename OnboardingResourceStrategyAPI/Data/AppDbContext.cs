using Microsoft.EntityFrameworkCore;

public class AppDbContext : DbContext
{
    public DbSet<OnboardingSession> OnboardingSessions { get; set; }
    public DbSet<User> Users { get; set; }

    public AppDbContext(DbContextOptions<AppDbContext> options)
        : base(options)
    {
    }
}