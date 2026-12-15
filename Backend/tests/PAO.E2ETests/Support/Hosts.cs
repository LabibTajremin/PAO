using System.Collections.Concurrent;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using PAO.Infrastructure.Hosting;

namespace PAO.E2ETests.Support;

/// <summary>Runs the built hosts as processes, as the image does, and records what they print.</summary>
public sealed class Hosts
{
    private static readonly string Home = PaoPaths.Resolve(AppContext.BaseDirectory, null).Home;

    /// <summary>Every line the started hosts wrote, stdout and stderr together.</summary>
    public ConcurrentQueue<string> Output { get; } = new();

    /// <summary>A loopback port nothing listens on yet.</summary>
    public static int FreePort()
    {
        using var listener = new TcpListener(IPAddress.Loopback, 0);
        listener.Start();
        return ((IPEndPoint)listener.LocalEndpoint).Port;
    }

    /// <summary>Starts `project`'s built dll with `environment` and `args`.</summary>
    public Process Start(string project, IReadOnlyDictionary<string, string> environment, params string[] args)
    {
        var info = new ProcessStartInfo("dotnet") { RedirectStandardOutput = true, RedirectStandardError = true };
        info.ArgumentList.Add(Dll(project));
        foreach (var arg in args)
        {
            info.ArgumentList.Add(arg);
        }
        foreach (var (key, value) in environment)
        {
            info.Environment[key] = value;
        }
        info.Environment["Logging__WriteFiles"] = "false";
        var process = Process.Start(info)!;
        process.OutputDataReceived += (_, line) => Output.Enqueue(line.Data ?? string.Empty);
        process.BeginOutputReadLine();
        process.ErrorDataReceived += (_, line) => Output.Enqueue(line.Data ?? string.Empty);
        process.BeginErrorReadLine();
        return process;
    }

    /// <summary>Runs the migrator to completion and returns its exit code.</summary>
    public async Task<int> Migrate(IReadOnlyDictionary<string, string> environment, params string[] args)
    {
        using var migrate = Start("PAO.Migrator", environment, args);
        await migrate.WaitForExitAsync();
        return migrate.ExitCode;
    }

    /// <summary>Waits until a line containing `text` was printed; output is read asynchronously.</summary>
    public async Task<bool> Printed(string text)
    {
        for (var i = 0; i < 80; i++)
        {
            if (Output.Any(l => l.Contains(text, StringComparison.Ordinal)))
            {
                return true;
            }
            await Task.Delay(250);
        }
        return false;
    }

    /// <summary>GETs `url` until the host answers.</summary>
    public static async Task<HttpResponseMessage> Poll(string url)
    {
        using var http = new HttpClient();
        for (var i = 0; i < 160; i++)
        {
            try
            {
                return await http.GetAsync(url);
            }
            catch (HttpRequestException)
            {
                await Task.Delay(250);
            }
        }
        throw new TimeoutException(url);
    }

    /// <summary>Kills the host and waits for it to go.</summary>
    public static async Task Stop(Process process)
    {
        process.Kill(entireProcessTree: true);
        await process.WaitForExitAsync();
    }

    private static string Dll(string project)
    {
        var release = AppContext.BaseDirectory.Contains($"{Path.DirectorySeparatorChar}Release{Path.DirectorySeparatorChar}", StringComparison.Ordinal);
        return Path.Combine(Home, "src", project, "bin", release ? "Release" : "Debug", "net10.0", project + ".dll");
    }
}
