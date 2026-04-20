using System;
using System.IO;
using System.Threading.Tasks;
using System.Threading.Channels;
using System.Collections.Concurrent;

class ChannelWriteDemo
{
    public  async Task Run()
    {
        var channel = Channel.CreateUnbounded<string>();
        var bag = new ConcurrentBag<string>();

        string path = "log.txt"; // your large file

        // ✅ Producer (Reads file dynamically)
        var producer = Task.Run(async () =>
        {
            using var reader = new StreamReader(path);

            while (!reader.EndOfStream)
            {
                var line = await reader.ReadLineAsync();

                if (line != null)
                {
                    await channel.Writer.WriteAsync(line);
                }
            }

            channel.Writer.Complete(); // IMPORTANT
        });

        // ✅ Consumers (Parallel Processing)
        var consumers = new Task[Environment.ProcessorCount];

        for (int i = 0; i < consumers.Length; i++)
        {
            consumers[i] = Task.Run(async () =>
            {
                await foreach (var item in channel.Reader.ReadAllAsync())
                {
                    if (item.Contains("ERROR") || item.Contains("Unauthorized"))
                    {
                        bag.Add(item);
                    }
                }
            });
        }

        await Task.WhenAll(consumers);

        Console.WriteLine("Threats Found: " + bag.Count);
    }
}