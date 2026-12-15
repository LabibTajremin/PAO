using System.Net;
using Amazon.Runtime;
using Amazon.S3;
using Amazon.S3.Model;
using PAO.Infrastructure.Configuration;

namespace PAO.Infrastructure.Storage;

/// <summary>Thrown when an object does not exist.</summary>
public sealed class ObjectNotFoundException(string bucket, string key) : Exception($"object not found: {bucket}/{key}");

/// <summary>An object's stored metadata.</summary>
public sealed record ObjectInfo(long Size, string ContentType);

/// <summary>A presigned upload: the URL and the headers the client must send with the PUT.</summary>
public sealed record PresignedUpload(string Url, IReadOnlyDictionary<string, string> Headers);

/// <summary>
/// S3-compatible object storage (RustFS locally, any S3 in production): presigned uploads
/// and downloads, metadata checks and deletes (PRD §6.6). Buckets are private; clients only
/// get short-lived URLs, signed for the endpoint devices reach.
/// </summary>
public sealed class ObjectStore : IDisposable
{
    private readonly AmazonS3Client client;
    private readonly AmazonS3Client presigner;
    private readonly bool ensureEncryption;

    /// <summary>Connects to the configured endpoint; presigns for the public one.</summary>
    public ObjectStore(StorageOptions options)
    {
        ensureEncryption = options.EnsureEncryption;
        client = Build(options, options.Endpoint);
        presigner = Build(options, string.IsNullOrEmpty(options.PublicEndpoint) ? options.Endpoint : options.PublicEndpoint);
    }

    /// <summary>
    /// A URL accepting one PUT of `contentType` until `ttl` passes; with `size`, the length
    /// is signed too, so storage refuses a file of any other size.
    /// </summary>
    public async Task<PresignedUpload> PresignPut(string bucket, string key, string contentType, TimeSpan ttl, long? size = null)
    {
        var request = new GetPreSignedUrlRequest
        {
            BucketName = bucket,
            Key = key,
            Verb = HttpVerb.PUT,
            ContentType = contentType,
            Expires = DateTime.UtcNow + ttl,
            Protocol = ProtocolOf(presigner),
        };
        if (size is { } length)
        {
            request.Headers.ContentLength = length;
        }
        var url = await presigner.GetPreSignedURLAsync(request);
        return new PresignedUpload(url, new Dictionary<string, string> { ["Content-Type"] = contentType });
    }

    /// <summary>A URL that downloads the object until `ttl` passes (5 minutes for documents).</summary>
    public Task<string> PresignGet(string bucket, string key, TimeSpan ttl)
    {
        return presigner.GetPreSignedURLAsync(new GetPreSignedUrlRequest
        {
            BucketName = bucket,
            Key = key,
            Verb = HttpVerb.GET,
            Expires = DateTime.UtcNow + ttl,
            Protocol = ProtocolOf(presigner),
        });
    }

    /// <summary>Returns the object's metadata or throws <see cref="ObjectNotFoundException"/>.</summary>
    public async Task<ObjectInfo> Head(string bucket, string key, CancellationToken cancellationToken)
    {
        try
        {
            var meta = await client.GetObjectMetadataAsync(bucket, key, cancellationToken);
            return new ObjectInfo(meta.ContentLength, meta.Headers.ContentType ?? string.Empty);
        }
        catch (AmazonS3Exception error) when (error.StatusCode == HttpStatusCode.NotFound)
        {
            throw new ObjectNotFoundException(bucket, key);
        }
    }

    /// <summary>Stores `content` under `key`; used by seeding and tests.</summary>
    public Task Put(string bucket, string key, string contentType, Stream content, CancellationToken cancellationToken) =>
        client.PutObjectAsync(new PutObjectRequest { BucketName = bucket, Key = key, ContentType = contentType, InputStream = content }, cancellationToken);

    /// <summary>Removes an object; deleting a missing object succeeds.</summary>
    public Task Delete(string bucket, string key, CancellationToken cancellationToken) =>
        client.DeleteObjectAsync(bucket, key, cancellationToken);

    /// <summary>
    /// Creates the bucket when missing and, unless Storage:EnsureEncryption is off, asks for
    /// default AES-256 server-side encryption, so documents are encrypted at rest (PRD §6.6).
    /// A bucket another instance created meanwhile counts as present.
    /// </summary>
    public async Task EnsureBucket(string bucket, CancellationToken cancellationToken)
    {
        try
        {
            await Create(bucket, cancellationToken);
        }
        catch (AmazonServiceException error)
        {
            throw new StorageSetupException($"bucket {bucket} is not reachable ({error.Message})", error);
        }
        if (!ensureEncryption)
        {
            return;
        }
        await client.PutBucketEncryptionAsync(new PutBucketEncryptionRequest
        {
            BucketName = bucket,
            ServerSideEncryptionConfiguration = new ServerSideEncryptionConfiguration
            {
                ServerSideEncryptionRules = [new ServerSideEncryptionRule { ServerSideEncryptionByDefault = new ServerSideEncryptionByDefault { ServerSideEncryptionAlgorithm = ServerSideEncryptionMethod.AES256 } }],
            },
        }, cancellationToken);
    }

    private async Task Create(string bucket, CancellationToken cancellationToken)
    {
        try
        {
            // A one-key listing, not the SDK's ACL-based existence check: Supabase and R2
            // implement listing but not bucket ACLs.
            await List(bucket, cancellationToken);
            return;
        }
        catch (AmazonS3Exception error) when (error.StatusCode == HttpStatusCode.NotFound)
        {
            // Missing: create it below.
        }
        try
        {
            await client.PutBucketAsync(new PutBucketRequest { BucketName = bucket }, cancellationToken);
        }
        catch (AmazonS3Exception error) when (error.ErrorCode == "BucketAlreadyOwnedByYou")
        {
            // The API and the worker start together; whichever creates it second lands here.
        }
    }

    /// <summary>The public bucket's folder of catalog icons (ADR-0039).</summary>
    public const string IconFolder = "catalog-icons";

    /// <summary>The public bucket's folder of app artwork (ADR-0040).</summary>
    public const string ArtworkFolder = "artwork";

    /// <summary>The folders of the public bucket devices read without signing; nothing else is readable.</summary>
    public static readonly IReadOnlyList<string> PublicFolders = [IconFolder, ArtworkFolder];

    /// <summary>
    /// Lets anyone read objects under <see cref="PublicFolders"/> in `bucket`, and nothing else;
    /// setting it again replaces the bucket's policy with the same one.
    /// </summary>
    public Task AllowPublicRead(string bucket, CancellationToken cancellationToken) =>
        client.PutBucketPolicyAsync(new PutBucketPolicyRequest
        {
            BucketName = bucket,
            Policy = $$"""
                {"Version":"2012-10-17","Statement":[{"Sid":"PublicAppAssets","Effect":"Allow","Principal":{"AWS":["*"]},"Action":["s3:GetObject"],"Resource":[{{string.Join(",", PublicFolders.Select(f => $"\"arn:aws:s3:::{bucket}/{f}/*\""))}}]}]}
                """,
        }, cancellationToken);

    /// <summary>
    /// Where devices read the public bucket, without a trailing slash: `Storage:PublicBaseUrl`
    /// (a CDN in front of it), else the public endpoint and the bucket name.
    /// </summary>
    public static string PublicBase(StorageOptions s) => string.IsNullOrEmpty(s.PublicBaseUrl)
        ? $"{(string.IsNullOrEmpty(s.PublicEndpoint) ? s.Endpoint : s.PublicEndpoint).TrimEnd('/')}/{s.BucketPublic}"
        : s.PublicBaseUrl.TrimEnd('/');

    /// <summary>Checks that storage answers and the bucket exists, for readiness.</summary>
    public Task Ping(string bucket, CancellationToken cancellationToken) => List(bucket, cancellationToken);

    private Task List(string bucket, CancellationToken cancellationToken) =>
        client.ListObjectsV2Async(new ListObjectsV2Request { BucketName = bucket, MaxKeys = 1 }, cancellationToken);

    /// <summary>Closes the HTTP connections.</summary>
    public void Dispose()
    {
        client.Dispose();
        presigner.Dispose();
    }

    private static AmazonS3Client Build(StorageOptions options, string endpoint) => new(
        new BasicAWSCredentials(options.AccessKey, options.SecretKey),
        new AmazonS3Config
        {
            ServiceURL = endpoint,
            ForcePathStyle = true,
            AuthenticationRegion = options.Region,
            // Presigned uploads come from phones that cannot add SDK checksum headers.
            RequestChecksumCalculation = RequestChecksumCalculation.WHEN_REQUIRED,
            ResponseChecksumValidation = ResponseChecksumValidation.WHEN_REQUIRED,
        });

    private static Protocol ProtocolOf(AmazonS3Client s3) =>
        s3.Config.ServiceURL.StartsWith("https:", StringComparison.OrdinalIgnoreCase) ? Protocol.HTTPS : Protocol.HTTP;
}
