using PAO.EF.Catalog;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Common;

namespace PAO.Core.Areas.Catalog.Services;

/// <summary>Turns stored tiles into layouts and checks the admin's edits (ADR-0046).</summary>
public static class HomeLayoutRules
{
    /// <summary>The tiles home shows before "All".</summary>
    public const int Shown = 7;

    /// <summary>
    /// The full list for `keys` (every tile the app can show, in default order): stored tiles
    /// first, in their order, then the rest. Stored tiles for keys that no longer exist are
    /// dropped. New partner screens and, before any edit, every service are visible; a service
    /// added after the first edit stays hidden until the admin places it.
    /// </summary>
    public static IReadOnlyList<HomeLayoutItem> Merge(IReadOnlyList<HomeTileRecord> rows, IReadOnlyList<string> keys, bool newVisible)
    {
        var known = keys.ToHashSet();
        var stored = rows.Where(r => known.Contains(r.TileKey)).OrderBy(r => r.Ordinal).Select(Item).ToList();
        var placed = stored.Select(i => i.Key).ToHashSet();
        var fresh = rows.Count == 0 || newVisible;
        return [.. stored, .. keys.Where(k => !placed.Contains(k)).Select(k => new HomeLayoutItem { Key = k, Visible = fresh })];
    }

    /// <summary>The first seven visible tiles, at their pinned size or the one their place gives.</summary>
    public static HomeLayoutView Public(IReadOnlyList<HomeLayoutItem> items) => new()
    {
        Tiles = [.. items.Where(i => i.Visible).Take(Shown).Select((i, n) => new HomeTileView { Key = i.Key, Size = i.Size ?? SizeAt(n), Badge = i.Badge, Title = i.Title, Subtitle = i.Subtitle })],
    };

    /// <summary>`large` for places 1–2, `medium` for 3–4, `small` after.</summary>
    public static string SizeAt(int index) => index switch
    {
        < 2 => "large",
        < 4 => "medium",
        _ => "small",
    };

    /// <summary>Whether every key is known and used once, and every badge and text is whole.</summary>
    public static bool IsValid(HomeLayoutInput input, IReadOnlyList<string> keys)
    {
        var known = keys.ToHashSet();
        return input.Items.All(i => known.Contains(i.Key) && ValidBadge(i.Badge) && Fits(i.Title, 40) && Fits(i.Subtitle, 60)
                && (i.Size is null || HomeTileSizes.All.Contains(i.Size)))
            && input.Items.Select(i => i.Key).Distinct().Count() == input.Items.Count;
    }

    /// <summary>The rows that store `input` for `app`.</summary>
    public static IReadOnlyList<HomeTileRecord> Rows(string app, HomeLayoutInput input) =>
        [.. input.Items.Select((i, n) => new HomeTileRecord
        {
            App = app,
            TileKey = i.Key,
            Ordinal = n + 1,
            Visible = i.Visible,
            BadgeKind = i.Badge?.Kind,
            BadgeTextEn = i.Badge?.Text?.En.Trim(),
            BadgeTextBn = i.Badge?.Text?.Bn.Trim(),
            TitleEn = i.Title?.En.Trim(),
            TitleBn = i.Title?.Bn.Trim(),
            SubtitleEn = i.Subtitle?.En.Trim(),
            SubtitleBn = i.Subtitle?.Bn.Trim(),
            Size = i.Size,
        })];

    private static bool ValidBadge(HomeBadge? badge) => badge is null
        || (BadgeKinds.All.Contains(badge.Kind) && (badge.Kind == BadgeKinds.Custom) == (badge.Text is not null)
            && (badge.Text is null || (Whole(badge.Text.En) && Whole(badge.Text.Bn))));

    private static bool Whole(string text) => text.Trim().Length is > 0 and <= 24;

    private static bool Fits(Text? text, int max) =>
        text is null || (Within(text.En, max) && Within(text.Bn, max));

    private static bool Within(string text, int max) => text.Trim().Length >= 1 && text.Trim().Length <= max;

    private static Text? Pair(string? en, string? bn) => en is null || bn is null ? null : new Text { En = en, Bn = bn };

    private static HomeLayoutItem Item(HomeTileRecord r) => new()
    {
        Key = r.TileKey,
        Visible = r.Visible,
        Badge = r.BadgeKind is null ? null : new HomeBadge
        {
            Kind = r.BadgeKind,
            Text = r.BadgeTextEn is null ? null : new Text { En = r.BadgeTextEn, Bn = r.BadgeTextBn! },
        },
        Title = Pair(r.TitleEn, r.TitleBn),
        Subtitle = Pair(r.SubtitleEn, r.SubtitleBn),
        Size = r.Size,
    };
}
