namespace S3MultiUpload.Models
{
    public class FileUploadStatus
    {
        public string? FilePath { get; set; }
        public string? Status { get; set; } // Pending, Success, Failed
        public string? ErrorMessage { get; set; }
          public double Progress { get; set; }
    }
}