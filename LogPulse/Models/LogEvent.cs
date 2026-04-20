namespace LogPulse.Models
{
    public readonly struct LogEvent
    {
        public DateTime Timestamp { get; }

        public string CorellationId { get; }

        public string Priority { get; }

        public string Payload { get; }
        public LogEvent(DateTime timestamp, string corellationId, string priority, string payload)
        {
            Timestamp = timestamp;
            CorellationId = corellationId;
            Priority = priority;
            Payload = payload;
        }

    }
}