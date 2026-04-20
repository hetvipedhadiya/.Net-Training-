using Microsoft.EntityFrameworkCore;
using OnboardingResourceStrategyAPI;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlite("Data Source=onboarding.db"));

builder.Services.AddApiVersioning(x =>
    {
        x.DefaultApiVersion = new Microsoft.AspNetCore.Mvc.ApiVersion(1, 0);
        x.AssumeDefaultVersionWhenUnspecified = true;
        x.ReportApiVersions = true;
    });

builder.Services.AddScoped<JwtService>();
var app = builder.Build();

app.MapControllers();

app.Run();