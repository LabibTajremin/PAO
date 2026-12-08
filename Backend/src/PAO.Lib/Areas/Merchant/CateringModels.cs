namespace PAO.Lib.Areas.Merchant;

/// <summary>The `CatererSetupInput` body (M38; ADR-0051).</summary>
public sealed record CatererSetupInput
{
    /// <summary>Caters office lunches.</summary>
    public bool Office { get; init; }
    /// <summary>Caters parties.</summary>
    public bool Party { get; init; }
    /// <summary>The days, 0 being Sunday.</summary>
    public IReadOnlyList<int> Days { get; init; } = [];
    /// <summary>How far from the home base, 1–15 km.</summary>
    public int RadiusKm { get; init; }
    /// <summary>The fewest boxes per office order.</summary>
    public int MinBoxes { get; init; }
    /// <summary>The fewest guests per party.</summary>
    public int MinGuests { get; init; }
}

/// <summary>A caterer's setup (`CatererSetup`), also what other areas read.</summary>
public sealed record CatererSetupView
{
    /// <summary>False until saved; the values are then the defaults.</summary>
    public required bool Saved { get; init; }
    /// <summary>Caters office lunches.</summary>
    public required bool Office { get; init; }
    /// <summary>Caters parties.</summary>
    public required bool Party { get; init; }
    /// <summary>The days, 0 being Sunday.</summary>
    public required IReadOnlyList<int> Days { get; init; }
    /// <summary>How far from the home base.</summary>
    public required int RadiusKm { get; init; }
    /// <summary>The fewest boxes per office order.</summary>
    public required int MinBoxes { get; init; }
    /// <summary>The fewest guests per party.</summary>
    public required int MinGuests { get; init; }
}

/// <summary>The review states of a menu photo.</summary>
public static class MenuPhotoStatus
{
    /// <summary>The `"pending"` value.</summary>
    public const string Pending = "pending";
    /// <summary>The `"approved"` value.</summary>
    public const string Approved = "approved";
    /// <summary>The `"rejected"` value.</summary>
    public const string Rejected = "rejected";
}

/// <summary>The `MenuPhotosInput` body.</summary>
public sealed record MenuPhotosInput
{
    /// <summary>One to twelve uploads.</summary>
    public IReadOnlyList<Guid> MediaIds { get; init; } = [];
}

/// <summary>A menu photo (`MenuPhoto`, `AdminMenuPhoto`).</summary>
public sealed record MenuPhotoView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>The caterer, for the admin.</summary>
    public Guid? ProviderId { get; init; }
    /// <summary>The caterer's name, for the admin.</summary>
    public string? ProviderName { get; init; }
    /// <summary>The review state.</summary>
    public required string Status { get; init; }
    /// <summary>A short-lived link.</summary>
    public required string Url { get; init; }
    /// <summary>Why it was not approved.</summary>
    public string? RejectionReason { get; init; }
    /// <summary>When it was added.</summary>
    public required DateTimeOffset CreatedAt { get; init; }
}

/// <summary>The `MenuPhotoList` and `AdminMenuPhotoList` responses.</summary>
public sealed record MenuPhotoListView
{
    /// <summary>The photos.</summary>
    public required IReadOnlyList<MenuPhotoView> Items { get; init; }
}

/// <summary>The `StatusReason` body of a menu photo rejection.</summary>
public sealed record MenuPhotoRejectionInput
{
    /// <summary>Why, as the partner reads it.</summary>
    public string Reason { get; init; } = string.Empty;
}
