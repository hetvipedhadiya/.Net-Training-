using System.Threading.Channels;
using LogPulse.Analyzers;
using LogPulse.Models;
using LogPulse.Parsing;

namespace LogPulse.Concurrency
{
    public class WorkerPipeline
    {
        private readonly Channel<LogEvent> channel;
        private readonly SlidingWindowAnalyzer analyzer;

        public WorkerPipeline(SlidingWindowAnalyzer analyzer)
        {
            channel = Channel.CreateUnbounded<LogEvent>();
            this.analyzer = analyzer;
        }
       

        public async Task Produce(StreamReader reader)
        {
            while (!reader.EndOfStream)
            {
                var line = await reader.ReadLineAsync();
                if (line == null)
                {
                    continue;
                }


                try
                {
                    var log = LogParser.Parse(line);
                    await channel.Writer.WriteAsync(log);
                }
                catch (Exception ex)
                {
                    throw new Exception($"Failed to parse line: {line}", ex);
                }
            }
            channel.Writer.Complete();
        }

        public async Task Consume()
        {
            await foreach (var log in channel.Reader.ReadAllAsync())
            {
                analyzer.Add(log);
            }
        }
    }
}