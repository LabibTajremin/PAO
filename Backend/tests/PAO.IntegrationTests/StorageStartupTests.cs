using System.Net;
using System.Text;
using Microsoft.Extensions.Logging;
using PAO.Infrastructure.Registration;
using PAO.Infrastructure.Storage;
using PAO.TestKit;

namespace PAO.IntegrationTests;

public sealed class StorageStartupTests
{
    private const string Empty = "<?xml version=\"1.0\"?><ListBucketResult><Name>b</Name><KeyCount>0</KeyCount><MaxKeys>1</MaxKeys><IsTruncated>false</IsTruncated></ListBucketResult>";

    [Fact]
    public async Task A_provider_that_refuses_encryption_and_policies_still_starts_with_warnings()
    {
        // Supabase and R2: listing works, the bucket-wide settings come back as a bare 540.
        var (requests, logger) = await Prepare(r => r.HttpMethod == "GET" ? (200, Empty) : (540, string.Empty), policy: true);
        Assert.Equal(3, logger.Warnings.Count);
        Assert.Contains("S3_ENSURE_ENCRYPTION=false", logger.Warnings[0], StringComparison.Ordinal);
        Assert.Contains("S3_PUBLIC_READ_POLICY=false", logger.Warnings[2], StringComparison.Ordinal);
        Assert.DoesNotContain(requests, r => r.StartsWith("PUT /private ", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Without_the_policy_flag_no_policy_is_sent()
    {
        var (requests, logger) = await Prepare(r => r.HttpMethod == "GET" ? (200, Empty) : (200, string.Empty), policy: false);
        Assert.Empty(logger.Warnings);
        Assert.DoesNotContain(requests, r => r.Contains("policy", StringComparison.Ordinal));
        Assert.Contains(requests, r => r.Contains("encryption", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_bucket_that_cannot_be_reached_stops_the_start()
    {
        var error = await Assert.ThrowsAsync<InvalidOperationException>(() =>
            Prepare(_ => (403, "<?xml version=\"1.0\"?><Error><Code>AccessDenied</Code><Message>denied</Message></Error>"), policy: true));
        Assert.StartsWith("storage: bucket private is not reachable", error.Message, StringComparison.Ordinal);
        Assert.Contains("S3_ACCESS_KEY", error.Message, StringComparison.Ordinal);
    }

    private static async Task<(List<string> Requests, WarningLog Logger)> Prepare(Func<HttpListenerRequest, (int Status, string Body)> answer, bool policy)
    {
        var probe = new System.Net.Sockets.TcpListener(IPAddress.Loopback, 0);
        probe.Start();
        var port = ((IPEndPoint)probe.LocalEndpoint).Port;
        probe.Stop();
        using var listener = new HttpListener();
        listener.Prefixes.Add($"http://127.0.0.1:{port}/");
        listener.Start();
        var requests = new List<string>();
        Serve(listener, answer, requests);
        var options = TestSettings.Create().Storage;
        options.Endpoint = $"http://127.0.0.1:{port}";
        options.BucketPrivate = "private";
        options.BucketPublic = "public";
        options.PublicReadPolicy = policy;
        var logger = new WarningLog();
        using var store = new ObjectStore(options);
        try
        {
            await PlatformStartup.PrepareStorage(store, options, logger, CancellationToken.None);
        }
        finally
        {
            listener.Stop();
        }
        lock (requests)
        {
            return ([.. requests], logger);
        }
    }

    private static void Serve(HttpListener listener, Func<HttpListenerRequest, (int Status, string Body)> answer, List<string> requests) =>
        _ = Task.Run(async () =>
        {
            while (listener.IsListening)
            {
                var context = await listener.GetContextAsync();
                lock (requests)
                {
                    requests.Add($"{context.Request.HttpMethod} {context.Request.Url!.PathAndQuery}");
                }
                var (status, body) = answer(context.Request);
                context.Response.StatusCode = status;
                context.Response.ContentType = "application/xml";
                await context.Response.OutputStream.WriteAsync(Encoding.UTF8.GetBytes(body));
                context.Response.Close();
            }
        });

    private sealed class WarningLog : ILogger
    {
        public List<string> Warnings { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter)
        {
            if (logLevel == LogLevel.Warning)
            {
                Warnings.Add(formatter(state, exception));
            }
        }
    }
}
