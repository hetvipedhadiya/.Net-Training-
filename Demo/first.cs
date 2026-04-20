using System;
using System.Collections.Generic;
using System.IO;

class FileManagement
{

    public static void Main(string[] args)
    {
        FileManagement fm = new FileManagement();
        fm.demoMethod();

        ReadFileDemo readFileDemo = new ReadFileDemo();
        readFileDemo.Run();

        ChannelWriteDemo channelWriteDemo = new ChannelWriteDemo();
        channelWriteDemo.Run().Wait();

        ChunkDemo chunkDemo = new ChunkDemo();
        chunkDemo.Run();

        RecordTupleDemo recordTupleDemo = new RecordTupleDemo();
        recordTupleDemo.Run();

        NotEligibleForVotingException ex = new NotEligibleForVotingException("Age must be 18 or above to vote.");

        VotingSystem votingSystem = new VotingSystem();
        try
        {
            votingSystem.CheckEligibility(16);
        }
        catch (NotEligibleForVotingException e)
        {
            Console.WriteLine($"Voting Eligibility Check Failed: {e.Message}");
        }
        
    }
    public void demoMethod()
    {
        string inputPath = @"C:\Users\LENOVO\OneDrive\Desktop\HadoopDemo.txt";
        string infoPath  = @"C:\Users\LENOVO\OneDrive\Desktop\info.csv";
        string errorPath = @"C:\Users\LENOVO\OneDrive\Desktop\error.csv";
        string debugPath = @"C:\Users\LENOVO\OneDrive\Desktop\debug.csv";

        int linesPerChunk = 1000;

        using StreamWriter infoWriter  = new StreamWriter(infoPath, true);
        using StreamWriter errorWriter = new StreamWriter(errorPath, true);
        using StreamWriter debugWriter = new StreamWriter(debugPath, true);

      ;

        foreach (List<string> chunk in ReadFileInChunks(inputPath, linesPerChunk))
        {
            foreach (string line in chunk)
            {
                string[] parts = line.Split(' ', 4);
              //  Console.WriteLine($"Part 0: {parts[0]}, Part 1: {parts[1]}, Part 2: {parts[2]}, Part 3: {parts[3]}");
                if (parts.Length < 4)
                    continue;

                string date = parts[0];
                string time = parts[1];
                string level = parts[2];
                string message = parts[3];

                string csvLine = $"{date},{time},{level},\"{message}\"";

                //Console.WriteLine($"Date: {date}, Time: {time}, Level: {level}, Message: {message}");

                if (level.Contains("INFO"))
                    infoWriter.WriteLine(csvLine);

                else if (level.Contains("ERROR"))
                    errorWriter.WriteLine(csvLine);

                else if (level.Contains("DEBUG"))
                    debugWriter.WriteLine(csvLine);
            }

            Console.WriteLine($"Processed chunk of {chunk.Count} lines...");
        }

        Console.WriteLine("Processing Completed!");
    }

    static IEnumerable<List<string>> ReadFileInChunks(string filePath, int chunkSize)
    {
        using StreamReader reader = new StreamReader(filePath);

        List<string> chunk = new List<string>();

        while (!reader.EndOfStream)
        {
            string? line = reader.ReadLine();

            if (line != null)
                chunk.Add(line);

            if (chunk.Count >= chunkSize)
            {
                yield return chunk;
                chunk = new List<string>();
            }
        }

        if (chunk.Count > 0)
            yield return chunk;
    }
}