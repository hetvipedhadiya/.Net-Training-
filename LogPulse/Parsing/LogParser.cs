using System.Text.RegularExpressions;
using LogPulse.Exceptions;
using LogPulse.Models;

namespace LogPulse.Parsing;
public static class LogParser
{
    private static readonly Regex LogRegex =
        new Regex(@"^(?<timestamp>\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z)\s+
                    (?<cid>[A-F0-9]+)\s+
                    (?<priority>INFO|WARN|ERROR)\s+
                    (?<payload>.*)$",
        RegexOptions.Compiled | RegexOptions.IgnorePatternWhitespace);

    public static LogEvent Parse(string line)
    {
        var match = LogRegex.Match(line);
        if (!match.Success)
            throw new RecoverableParserException($"Invalid log format: {line}");

        var timestamp = DateTime.Parse(match.Groups["timestamp"].Value);
        var cid = match.Groups["cid"].Value;
        var priority = match.Groups["priority"].Value;
        var payload = match.Groups["payload"].Value;

        return new LogEvent(
        
            timestamp = timestamp,
            cid = cid,
            priority = priority,
            payload = payload
        );

    }
}