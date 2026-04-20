using LogPulse.Concurrency;
using LogPulse.Analyzers;

string file;

if (args.Length == 0)
{
    file = Path.Combine(Directory.GetCurrentDirectory(), "logs.txt");
    Console.WriteLine("No file provided. Using default logs.txt...");
}
else
{
    file = args[0];
}

if (!File.Exists(file))
{
    Console.WriteLine($" File not found: {file}");
    return;
}

var analyzer = new SlidingWindowAnalyzer(60);
var pipeline = new WorkerPipeline(analyzer);

using var reader = new StreamReader(file);

var producer = pipeline.Produce(reader);
var consumers = new List<Task>();

for (int i = 0; i < Environment.ProcessorCount; i++)
{
    consumers.Add(pipeline.Consume());
}

await producer;
await Task.WhenAll(consumers);


Console.WriteLine("Top Errors:");
foreach (var item in analyzer.TopK(10))
{
    Console.WriteLine($"{item.Item1} -> {item.Item2}");
}