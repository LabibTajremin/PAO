namespace PAO.Lib.Areas.Verification;

/// <summary>
/// Which verification sections a reviewer works (ADR-0047): a section is an item type, granted
/// by `verification:review:&lt;item_type&gt;` or, for every section, `verification:review:all`.
/// </summary>
public static class ReviewSections
{
    /// <summary>The permission that opens every section.</summary>
    public const string Everything = "verification:review:all";

    /// <summary>How long "Claim next" holds a partner's item for one reviewer.</summary>
    public static readonly TimeSpan ClaimFor = TimeSpan.FromMinutes(30);

    /// <summary>The permission that opens `itemType`'s section.</summary>
    public static string Permission(string itemType) => $"verification:review:{itemType}";

    /// <summary>The sections `permissions` open, in display order.</summary>
    public static IReadOnlyList<string> Of(IReadOnlyCollection<string> permissions) =>
        permissions.Contains(Everything)
            ? ItemType.All
            : [.. ItemType.All.Where(t => permissions.Contains(Permission(t)))];
}
