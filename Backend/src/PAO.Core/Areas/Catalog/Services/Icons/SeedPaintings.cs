using System.Security.Cryptography;
using PAO.Infrastructure.Configuration;
using PAO.Infrastructure.Storage;

namespace PAO.Core.Areas.Catalog.Services.Icons;

/// <summary>
/// Stores the seed's service paintings (`database/seed/services/&lt;key&gt;.webp`) as catalog icons,
/// so every app shows them from the public bucket and an admin can replace them like any upload
/// (ADR-0056). A file is named by its content hash: reseeding the same painting overwrites the
/// same object, and the name passes the stored-icon check when an admin saves the item.
/// </summary>
public sealed class SeedPaintings(ObjectStore store, PaoSettings settings, IconAddress address)
{
    /// <summary>The paintings' type.</summary>
    public const string ContentType = "image/webp";

    /// <summary>Uploads the painting of each of `keys` found in `folder`; returns the URL per key.</summary>
    public async Task<IReadOnlyDictionary<string, string>> Upload(string folder, IEnumerable<string> keys, CancellationToken cancellationToken)
    {
        var urls = new Dictionary<string, string>();
        foreach (var key in keys.Distinct())
        {
            var path = Path.Combine(folder, $"{key}.webp");
            if (!File.Exists(path))
            {
                // A key without a painting keeps its line icon in the apps.
                continue;
            }
            var file = await File.ReadAllBytesAsync(path, cancellationToken);
            var name = $"{Convert.ToHexStringLower(SHA256.HashData(file))[..32]}.webp";
            using (var content = new MemoryStream(file))
            {
                await store.Put(settings.Storage.BucketPublic, IconAddress.KeyOf(name), ContentType, content, cancellationToken);
            }
            urls[key] = address.UrlOf(name);
        }
        return urls;
    }
}
