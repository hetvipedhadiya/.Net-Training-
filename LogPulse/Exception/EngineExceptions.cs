namespace LogPulse.Exceptions;

public class LogPulseException : Exception
{
    public LogPulseException(string message) : base(message) {}
}

public class RecoverableParserException : LogPulseException
{
    public RecoverableParserException(string message) : base(message) {}
}

public class CriticalParserException : LogPulseException
{
    public CriticalParserException(string message) : base(message) {}
}