using System.Net;
using System.Text;

namespace PAO.E2ETests.Support;

/// <summary>
/// An S3 endpoint that behaves like the hosted stores PAO deploys on. Supabase Storage and
/// Cloudflare R2 list and store objects but answer bucket ACL, encryption and policy calls with a bare
/// 540; a paused Supabase project answers everything with 540.
/// </summary>
public sealed class FakeStorage : IDisposable
{
    private const string EmptyListing = "<?xml version=\"1.0\"?><ListBucketResult><Name>b</Name><KeyCount>0</KeyCount><MaxKeys>1</MaxKeys><IsTruncated>false</IsTruncated></ListBucketResult>";
    private readonly HttpListener listener = new();

    private FakeStorage(bool paused)
    {
        var port = Hosts.FreePort();
        Endpoint = $"http://127.0.0.1:{port}";
        listener.Prefixes.Add(Endpoint + "/");
        listener.Start();
        _ = Task.Run(() => Serve(paused));
    }

    /// <summary>The address to give as S3_ENDPOINT.</summary>
    public string Endpoint { get; }

    /// <summary>Lists objects; refuses bucket-wide settings with 540, as Supabase and R2 do.</summary>
    public static FakeStorage Hosted() => new(paused: false);

    /// <summary>Answers every request with 540, as a paused Supabase project does.</summary>
    public static FakeStorage Paused() => new(paused: true);

    /// <inheritdoc />
    public void Dispose() => listener.Close();

    private async Task Serve(bool paused)
    {
        while (listener.IsListening)
        {
            HttpListenerContext context;
            try
            {
                context = await listener.GetContextAsync();
            }
            catch (Exception error) when (error is HttpListenerException or ObjectDisposedException)
            {
                return;
            }
            var listing = !paused && context.Request.HttpMethod == "GET" && context.Request.QueryString["list-type"] == "2";
            // Object uploads (the seed's paintings and artwork) succeed; bucket-wide settings carry a query.
            var upload = !paused && context.Request.HttpMethod == "PUT" && context.Request.QueryString.Count == 0
                && context.Request.Url!.AbsolutePath.Trim('/').Contains('/', StringComparison.Ordinal);
            await context.Request.InputStream.CopyToAsync(Stream.Null);
            context.Response.StatusCode = listing || upload ? 200 : 540;
            context.Response.ContentType = "application/xml";
            await context.Response.OutputStream.WriteAsync(Encoding.UTF8.GetBytes(listing ? EmptyListing : string.Empty));
            context.Response.Close();
        }
    }
}
