using System;
using System.IO;

class ChunkDemo
{
    public void Run()
    {
        string path = "bigfile.txt";

        int bufferSize = 10 * 1024 * 1024; // 10MB
        char[] buffer = new char[bufferSize];

        int totalLines = 0;
        string longestLine = "";

        using (StreamReader reader = new StreamReader(path))
        {
            string line;
            while ((line = reader.ReadLine()) != null)
            {
                totalLines++;

                if (line.Length > longestLine.Length)
                {
                    longestLine = line;
                }
            }
        }

        Console.WriteLine($"Total Lines: {totalLines}");
        Console.WriteLine($"Longest Line Length: {longestLine.Length}");
    }
}