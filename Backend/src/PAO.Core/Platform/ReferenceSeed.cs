using System.Security.Cryptography;
using PAO.Core.Areas.Admin.Features.Appearance.Commands;
using PAO.Core.Areas.Catalog.Features.Seed.Commands;
using PAO.Infrastructure.Hosting;
using PAO.Lib.Mediator;

namespace PAO.Core.Platform;

/// <summary>What a reference seed wrote; `Ran` is false when the files were already seeded.</summary>
public sealed record ReferenceSeedResult(bool Ran, int Categories, int ArtworkSlots);

/// <summary>
/// The reference data every environment needs: the catalog with its service paintings and the
/// artwork slots, loaded from `database/seed/` by `migrate seed` and, with SEED_ON_START, by the
/// API at start on hosts with no pre-deploy step (ADR-0056).
/// </summary>
public static class ReferenceSeed
{
    /// <summary>The seed file under the backend home.</summary>
    public static string CatalogFile(PaoPaths paths) => Path.Combine(SeedFolder(paths), "catalog.yaml");

    /// <summary>The service paintings, one `&lt;icon key&gt;.webp` each (ADR-0052).</summary>
    public static string PaintingFolder(PaoPaths paths) => Path.Combine(SeedFolder(paths), "services");

    /// <summary>The seed illustrations, one `&lt;slot&gt;.svg` per artwork slot (ADR-0040).</summary>
    public static string ArtworkFolder(PaoPaths paths) => Path.Combine(SeedFolder(paths), "artwork");

    /// <summary>
    /// A hash of the catalog file, the paintings and the artwork, names and contents, so any change
    /// to what a seed would write gives a new value.
    /// </summary>
    public static string Fingerprint(PaoPaths paths)
    {
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        var files = new[] { PaintingFolder(paths), ArtworkFolder(paths) }
            .SelectMany(folder => Directory.GetFiles(folder).Order(StringComparer.Ordinal))
            .Prepend(CatalogFile(paths));
        foreach (var file in files)
        {
            hash.AppendData(System.Text.Encoding.UTF8.GetBytes(Path.GetRelativePath(paths.Home, file).Replace('\\', '/')));
            hash.AppendData(File.ReadAllBytes(file));
        }
        return Convert.ToHexStringLower(hash.GetHashAndReset());
    }

    /// <summary>
    /// Seeds the catalog and, when it ran, the artwork; with `onlyWhenChanged` it does nothing when
    /// the files match the last seed. The public bucket must exist (`PlatformStartup.PrepareStorage`).
    /// </summary>
    public static async Task<ReferenceSeedResult> Run(IServiceProvider services, PaoPaths paths, bool onlyWhenChanged, CancellationToken cancellationToken)
    {
        var (categories, _) = SeedFile.Parse(await File.ReadAllTextAsync(CatalogFile(paths), cancellationToken));
        bool ran;
        await using (var scope = services.CreateAsyncScope())
        {
            ran = await scope.ServiceProvider.GetRequiredService<IMediator>()
                .Send(new SeedCatalog(categories, PaintingFolder(paths), Fingerprint(paths), onlyWhenChanged), cancellationToken);
        }
        if (!ran)
        {
            return new ReferenceSeedResult(false, 0, 0);
        }
        await using var artwork = services.CreateAsyncScope();
        var slots = await artwork.ServiceProvider.GetRequiredService<IMediator>().Send(new SeedArtwork(ArtworkFolder(paths)), cancellationToken);
        return new ReferenceSeedResult(true, categories.Count, slots);
    }

    private static string SeedFolder(PaoPaths paths) => Path.Combine(paths.Home, "database", "seed");
}
