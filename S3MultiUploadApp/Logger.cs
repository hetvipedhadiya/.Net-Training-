using System;
using System.IO;

namespace S3MultiUpload.Helpers
{
    public static class Logger
    {
        private static readonly string logFilePath =
            @"C:\Users\hetvi-multiicon\AspNet\S3MultiUploadApp\logs.txt";

        private static readonly object lockObj = new object();

        public static void Info(string message)
        {
            Write("INFO", message);
        }

        public static void Error(string message)
        {
            Write("ERROR", message);
        }

        private static void Write(string type, string message)
        {
            string log = $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} [{type}] {message}";

            Console.WriteLine(log);

            lock (lockObj)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(logFilePath));
                File.AppendAllText(logFilePath, log + Environment.NewLine);
            }
        }
    }
}