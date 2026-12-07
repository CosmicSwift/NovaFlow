using System;
using System.Diagnostics;
using System.IO;
using System.Net.Http;
using System.Threading.Tasks;

class NovaFlowLauncher
{
    static async Task Main()
    {
        string[] fileUrls = { "https://example.com/novaflow/config.json", "https://example.com/novaflow/data.pak" };
        string targetDir = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "NovaFlow");
        string exePath = @"C:\Program Files\NovaFlow\NovaFlow.exe";

        try
        {
            Directory.CreateDirectory(targetDir);

            using var client = new HttpClient();
            client.Timeout = TimeSpan.FromMinutes(2);

            foreach (string url in fileUrls)
            {
                string fileName = Path.GetFileName(new Uri(url).AbsolutePath);
                string filePath = Path.Combine(targetDir, fileName);

                Console.WriteLine($"Downloading {fileName}...");
                byte[] fileData = await client.GetByteArrayAsync(url);
                await File.WriteAllBytesAsync(filePath, fileData);
                Console.WriteLine($"Saved to {filePath}");
            }

            if (!File.Exists(exePath))
            {
                throw new FileNotFoundException($"NovaFlow executable not found: {exePath}");
            }

            Console.WriteLine("Starting NovaFlow...");
            Process.Start(new ProcessStartInfo
            {
                FileName = exePath,
                UseShellExecute = true
            });
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine($"NovaFlow installation failed: {ex.Message}");
            Environment.ExitCode = 1;
        }
    }
}
