using System;
using System.IO;
using System.Text.RegularExpressions;
using System.Collections.Generic;

class ReadFileDemo
{
    public  void Run()
    {
        string path = "log.txt";

        var info = new List<string>();
        var error = new List<string>();
        var warn = new List<string>();

        Regex regex = new Regex(@"(\d{4}-\d{2}-\d{2})\s+(INFO|ERROR|WARN)\s+(.*)");

        using (FileStream fs = new FileStream(path, FileMode.Open, FileAccess.Read))
        using (StreamReader reader = new StreamReader(fs))
        {
            string line;
            while ((line = reader.ReadLine()) != null)
            {
                var match = regex.Match(line);

                if (match.Success)
                {
                    string level = match.Groups[2].Value;

                    if (level == "INFO") info.Add(line);
                    else if (level == "ERROR") error.Add(line);
                    else if (level == "WARN") warn.Add(line);
                }
            }
        }

        File.WriteAllLines("info.csv", info);
        File.WriteAllLines("error.csv", error);
        File.WriteAllLines("warn.csv", warn);

        Console.WriteLine($"INFO: {info.Count}, ERROR: {error.Count}, WARN: {warn.Count}");
    }
}