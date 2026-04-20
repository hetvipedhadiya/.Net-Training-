using S3MultiUpload.Services;

class Program
{
    static async Task Main(string[] args)
    {
        var uploader = new S3Uploader();

        string folderPath = @"C:\Users\hetvi-multiicon\AspNet\S3MultiUploadApp";

       
        uploader.LoadFilesFromFolder(folderPath);

        await uploader.StartUpload(5);

        uploader.PrintSummary();

        Console.WriteLine("Process Completed!");
    }
}