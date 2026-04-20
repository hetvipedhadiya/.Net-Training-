using System.Collections.Generic;
using System.Linq;
using LogPulse.Models;

namespace LogPulse.Analyzers
{
    public class SlidingWindowAnalyzer
    {
        private readonly Dictionary<string, int> frequency = new();
        private readonly Queue<(DateTime timestamp, string pattern)> window = new();

        private readonly int windowSeconds;

        public SlidingWindowAnalyzer(int seconds)
        {
            windowSeconds = seconds;
        }

        public void Add(LogEvent log)
        {
            var pattern = log.Payload;
           
            if (!frequency.ContainsKey(pattern))
                frequency[pattern] = 0;

            frequency[pattern]++;

            window.Enqueue((log.Timestamp, pattern));

            Cleanup(log.Timestamp);
        }

        private void Cleanup(DateTime currentTime)
        {
            var limit = currentTime.AddSeconds(-windowSeconds);

            while (window.Count > 0 && window.Peek().timestamp < limit)
            {
                var old = window.Dequeue();

                if (frequency.ContainsKey(old.pattern))
                {
                    frequency[old.pattern]--;

                   
                    if (frequency[old.pattern] <= 0)
                    {
                        frequency.Remove(old.pattern);
                    }
                }
            }
        }

        public IEnumerable<(string, int)> TopK(int k)
        {
            return frequency
                .Where(kv => kv.Value > 0) 
                .OrderByDescending(kv => kv.Value)
                .Take(k)
                .Select(kv => (kv.Key, kv.Value));
        }
    }
}