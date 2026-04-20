using Microsoft.EntityFrameworkCore;
using StudentSqldemoAPI.Models;


namespace StudentSqldemoAPI.Data
{
    public class UserDbContext : DbContext
    {
        public UserDbContext(DbContextOptions<UserDbContext> options)
            : base(options) { }

        public DbSet<UserModel> Users { get; set; }
    }
}