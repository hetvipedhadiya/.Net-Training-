using Microsoft.Extensions.Logging;

namespace LogPulse.Logging
{
    public static class LoggerSetup
    {
       public static ILoggerFactory CreateLoggerFactory()
        {
            return LoggerFactory.Create(builder =>
            {
                builder.AddConsole();
            });
        }
    }
}