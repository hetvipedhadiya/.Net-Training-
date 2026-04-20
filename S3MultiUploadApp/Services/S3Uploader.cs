using Amazon;
using Amazon.S3;
using Amazon.S3.Transfer;
using S3MultiUpload.Models;
using S3MultiUpload.Helpers;
using System.Collections.Concurrent;

namespace S3MultiUpload.Services
{
    public class S3Uploader
    {
//        private readonly string bucketName = "s3-interns-demo";
     //   private readonly string folderName = "hetvi";

        private int totalFiles = 0;
        private int completedFiles = 0;

        private readonly AmazonS3Client s3Client;

        private readonly ConcurrentQueue<string> fileQueue = new();
        private readonly ConcurrentDictionary<string, FileUploadStatus> statusMap = new();
        private readonly ConcurrentBag<Exception> exceptions = new();

       

       
        public void LoadFilesFromFolder(string folderPath)
        {
            var files = Directory.GetFiles(folderPath)
                .Where(f =>
                    (f.EndsWith(".csv") ||
                     f.EndsWith(".xml") ||
                     f.EndsWith(".log") ||
                     f.EndsWith(".json") ||
                     f.EndsWith(".txt") ||
                     f.EndsWith(".html"))
                     && !f.Contains("logs.txt")
                )
                .ToList();

            totalFiles = files.Count; 

            foreach (var file in files)
            {
                fileQueue.Enqueue(file);

                statusMap[file] = new FileUploadStatus
                {
                    FilePath = file,
                    Status = "Pending",
                    Progress = 0
                };
            }
        }

     
        public async Task StartUpload(int threadCount = 3)
        {
            var tasks = new List<Task>();

            for (int i = 0; i < threadCount; i++)
            {
                tasks.Add(Task.Run(Worker));
            }

            await Task.WhenAll(tasks);
        }
        
        private async Task Worker()
        {
            while (fileQueue.TryDequeue(out string? filePath))
            {
                string fileName = Path.GetFileName(filePath);

                try
                {
                    string key = $"{folderName}/{fileName}";

                    int remaining = fileQueue.Count;

                    string nextFile = fileQueue.TryPeek(out var next)
                        ? Path.GetFileName(next)
                        : "None";

                    Logger.Info($"[THREAD {Task.CurrentId}] START: {fileName}");
                    Logger.Info($"Next: {nextFile} | Remaining: {remaining}");

                    var transfer = new TransferUtility(s3Client);

                    var request = new TransferUtilityUploadRequest
                    {
                        FilePath = filePath,
                        BucketName = bucketName,
                        Key = key
                    };

                    
                    request.UploadProgressEvent += (sender, e) =>
                    {
                        double percent = (e.TransferredBytes * 100.0) / e.TotalBytes;

                        statusMap[filePath].Progress = percent;

                        Logger.Info(
                            $"[THREAD {Task.CurrentId}] {fileName} → {percent:F2}% | Remaining: {fileQueue.Count}"
                        );
                    };

                    await transfer.UploadAsync(request);

                    statusMap[filePath].Status = "Uploaded";
                    statusMap[filePath].Progress = 100;

                    int done = Interlocked.Increment(ref completedFiles);

                    Logger.Info($" DONE: {fileName} | Completed: {done}/{totalFiles}");
                }
                catch (Exception ex)
                {
                    statusMap[filePath].Status = "Failed";
                    statusMap[filePath].ErrorMessage = ex.Message;

                    exceptions.Add(ex);

                    Logger.Error($" FAILED: {fileName} | {ex.Message}");
                }
            }
        }

        public void PrintSummary()
        {
            Logger.Info("===== FINAL REPORT =====");

            foreach (var item in statusMap)
            {
                Logger.Info($"{item.Key} → {item.Value.Status} ({item.Value.Progress:F2}%)");

                if (item.Value.Status == "Failed")
                {
                    Logger.Error($"Error: {item.Value.ErrorMessage}");
                }
            }

            Logger.Info($"Total Errors: {exceptions.Count}");
        }
    }
}