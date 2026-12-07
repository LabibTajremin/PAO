using System.Security.Cryptography;
using PAO.Core.Areas.Admin.Repositories;
using PAO.Core.Areas.Admin.Services;
using PAO.Lib.Areas.Admin;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Admin.Features.Appearance.Commands;

/// <summary>
/// Uploads the seed illustrations (`database/seed/artwork/&lt;slot&gt;.webp`, or `.svg` for a
/// drawn one, ADR-0044) and records them;
/// `migrate seed` runs it. Idempotent: a seed is stored under its content hash, and slots an
/// admin replaced keep their image. Returns how many slots have a seed file.
/// </summary>
public sealed record SeedArtwork(string Folder) : ICommand<int>;

/// <summary>Stores and records every seed file found.</summary>
public sealed class SeedArtworkHandler(ArtworkStore files, ArtworkRepository repository) : IRequestHandler<SeedArtwork, int>
{
    // A painted WebP wins over a leftover drawing of the same slot.
    private static readonly string[] Seeds = [ArtworkFiles.Webp, ArtworkFiles.Svg];

    /// <inheritdoc />
    public async Task<int> Handle(SeedArtwork request, CancellationToken cancellationToken)
    {
        var seeded = 0;
        foreach (var slot in ArtworkSlots.All)
        {
            var seed = Seeds.Select(type => (Type: type, Path: Path.Combine(request.Folder, $"{slot.Key}.{ArtworkFiles.Extension(type)}")))
                .FirstOrDefault(s => File.Exists(s.Path));
            if (seed.Path is null)
            {
                continue;
            }
            var file = ArtworkStore.Checked(slot, seed.Type, await File.ReadAllBytesAsync(seed.Path, cancellationToken));
            var name = $"seed-{Convert.ToHexStringLower(SHA256.HashData(file))[..16]}.{ArtworkFiles.Extension(seed.Type)}";
            await repository.Seed(slot.Key, await files.PutAs(slot.Key, name, seed.Type, file, cancellationToken), cancellationToken);
            seeded++;
        }
        return seeded;
    }
}
