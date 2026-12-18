using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Catalog;
using PAO.Infrastructure.Data;

namespace PAO.Core.Areas.Catalog.Repositories;

/// <summary>Reads and replaces `catalog.home_tiles`; writes join the command's transaction.</summary>
public sealed class HomeLayoutRepository(PaoDbContext db, IClock clock)
{
    /// <summary>The stored tiles of `app` in order.</summary>
    public Task<List<HomeTileRecord>> List(string app, CancellationToken cancellationToken) =>
        db.Set<HomeTileRecord>().AsNoTracking().Where(t => t.App == app).OrderBy(t => t.Ordinal).ToListAsync(cancellationToken);

    /// <summary>Replaces every tile of `app` with `rows` in one statement each.</summary>
    public async Task Replace(string app, IReadOnlyList<HomeTileRecord> rows, CancellationToken cancellationToken)
    {
        await db.Database.ExecuteSqlAsync($"DELETE FROM catalog.home_tiles WHERE app = {app}", cancellationToken);
        var keys = rows.Select(r => r.TileKey).ToArray();
        var ordinals = rows.Select(r => r.Ordinal).ToArray();
        var visible = rows.Select(r => r.Visible).ToArray();
        var kinds = rows.Select(r => r.BadgeKind).ToArray();
        var en = rows.Select(r => r.BadgeTextEn).ToArray();
        var bn = rows.Select(r => r.BadgeTextBn).ToArray();
        var te = rows.Select(r => r.TitleEn).ToArray();
        var tb = rows.Select(r => r.TitleBn).ToArray();
        var se = rows.Select(r => r.SubtitleEn).ToArray();
        var sb = rows.Select(r => r.SubtitleBn).ToArray();
        var sizes = rows.Select(r => r.Size).ToArray();
        await db.Database.ExecuteSqlAsync($"""
            INSERT INTO catalog.home_tiles (app, tile_key, ordinal, visible, badge_kind, badge_text_en, badge_text_bn,
                title_en, title_bn, subtitle_en, subtitle_bn, size, updated_at)
            SELECT {app}, k, o, v, b, e, n, te, tb, se, sb, z, {clock.Now}
            FROM unnest({keys}::text[], {ordinals}::int[], {visible}::boolean[], {kinds}::text[], {en}::text[], {bn}::text[],
                {te}::text[], {tb}::text[], {se}::text[], {sb}::text[], {sizes}::text[])
                AS t(k, o, v, b, e, n, te, tb, se, sb, z)
            """, cancellationToken);
    }
}
