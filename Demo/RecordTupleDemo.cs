using System;
using System.Collections.Generic;
using System.Linq;

record LogEntry(string Level, string Message);

class RecordTupleDemo
{
    public void Run()
    {
        var logs = new List<LogEntry>
        {
            new LogEntry("INFO", "Login"),
            new LogEntry("ERROR", "Disk Full"),
            new LogEntry("INFO", "Logout"),
            new LogEntry("WARN", "Access Denied")
        };

        var grouped = logs.GroupBy(x => x.Level)
                          .Select(g => (Level: g.Key, Count: g.Count()));

        foreach (var item in grouped)
        {
            Console.WriteLine($"{item.Level}: {item.Count}");
        }
    }
}