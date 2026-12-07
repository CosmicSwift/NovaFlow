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
        string targetDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "NovaFlow");
        string exePath = @"C:\Program Files\NovaFlow\NovaFlow.exe";

        Directory.CreateDirectory(targetDir);
        using var client = new HttpClient();
        foreach (string url in fileUrls)
        {
            string filePath = Path.Combine(targetDir, Path.GetFileName(url));
            byte[] fileData = await client.GetByteArrayAsync(url);
            await File.WriteAllBytesAsync(filePath, fileData);
        }

        if (File.Exists(exePath))
        {
            Process.Start(exePath);
        }
    }
}
