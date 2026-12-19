using System.Text.Json.Serialization;
using PAO.Lib.Common;

namespace PAO.Lib.Areas.Catalog;

/// <summary>The apps whose home the admin lays out (ADR-0046).</summary>
public static class HomeApps
{
    /// <summary>The customer app: tiles are services.</summary>
    public const string Customer = "customer";
    /// <summary>The partner app: tiles are fixed screens.</summary>
    public const string Partner = "partner";
    /// <summary>The partner screens a tile can open, in their default order (M15).</summary>
    public static readonly IReadOnlyList<string> PartnerTiles =
        ["earnings", "jobs", "documents", "schedule", "ratings", "training", "help"];
}

/// <summary>The card sizes of a home tile.</summary>
public static class HomeTileSizes
{
    /// <summary>Every size, largest first.</summary>
    public static readonly IReadOnlyList<string> All = ["large", "medium", "small"];
}

/// <summary>Badge kinds on a home tile; `custom` carries its own text.</summary>
public static class BadgeKinds
{
    /// <summary>Every kind.</summary>
    public static readonly IReadOnlyList<string> All = ["promo", "most_booked", "new", "custom"];
    /// <summary>The kind with the admin's own text.</summary>
    public const string Custom = "custom";
}

/// <summary>A badge on a home tile.</summary>
public sealed record HomeBadge
{
    /// <summary>`promo`, `most_booked`, `new` or `custom`.</summary>
    public required string Kind { get; init; }
    /// <summary>The text of a custom badge; absent otherwise.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? Text { get; init; }
}

/// <summary>One tile of a layout as the admin edits it; its place in the list is its order.</summary>
public sealed record HomeLayoutItem
{
    /// <summary>The service id (customer) or screen key (partner).</summary>
    public required string Key { get; init; }
    /// <summary>Whether it shows on home.</summary>
    public required bool Visible { get; init; }
    /// <summary>The badge; absent for none.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public HomeBadge? Badge { get; init; }
    /// <summary>The title; absent keeps what the app derives.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? Title { get; init; }
    /// <summary>The line under the title; absent keeps what the app derives.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? Subtitle { get; init; }
    /// <summary>`large`, `medium` or `small` as the admin pinned it; absent sizes it by place.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Size { get; init; }
}

/// <summary>The body of saveHomeLayout and the shape of getAdminHomeLayout.</summary>
public sealed record HomeLayoutInput
{
    /// <summary>Every tile, in order.</summary>
    public required IReadOnlyList<HomeLayoutItem> Items { get; init; }
}

/// <summary>A tile the app draws on home.</summary>
public sealed record HomeTileView
{
    /// <summary>The service id (customer) or screen key (partner).</summary>
    public required string Key { get; init; }
    /// <summary>`large`, `medium` or `small`: the admin's pinned size, else the tile's place.</summary>
    public required string Size { get; init; }
    /// <summary>The badge; absent for none.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public HomeBadge? Badge { get; init; }
    /// <summary>The title; absent keeps what the app derives.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? Title { get; init; }
    /// <summary>The line under the title; absent keeps what the app derives.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? Subtitle { get; init; }
}

/// <summary>The home of one app: at most seven tiles; "All" follows them in the app.</summary>
public sealed record HomeLayoutView
{
    /// <summary>The tiles, largest first.</summary>
    public required IReadOnlyList<HomeTileView> Tiles { get; init; }
}
