namespace PAO.Lib.Areas.Booking;

/// <summary>The query of `listCaterers` and `getCaterer` (C72, C73; ADR-0051).</summary>
public sealed record CatererQuery
{
    /// <summary>The catering service.</summary>
    public Guid ServiceId { get; init; }
    /// <summary>A saved address; or `Lat` and `Lng`.</summary>
    public Guid? AddressId { get; init; }
    /// <summary>The latitude.</summary>
    public double? Lat { get; init; }
    /// <summary>The longitude.</summary>
    public double? Lng { get; init; }
    /// <summary>`office` or `party`; any for one caterer.</summary>
    public string? Type { get; init; }
    /// <summary>The day, 0 being Sunday; any when absent.</summary>
    public int? Day { get; init; }
}

/// <summary>A caterer in the list (`CatererCard`).</summary>
public sealed record CatererCardView
{
    /// <summary>The caterer.</summary>
    public required Guid Id { get; init; }
    /// <summary>The name.</summary>
    public required string Name { get; init; }
    /// <summary>The average rating.</summary>
    public required double Rating { get; init; }
    /// <summary>The number of ratings.</summary>
    public required int RatingCount { get; init; }
    /// <summary>Caters office lunches.</summary>
    public required bool Office { get; init; }
    /// <summary>Caters parties.</summary>
    public required bool Party { get; init; }
    /// <summary>The days, 0 being Sunday.</summary>
    public required IReadOnlyList<int> Days { get; init; }
    /// <summary>How far the caterer delivers.</summary>
    public required int RadiusKm { get; init; }
    /// <summary>The distance to the customer.</summary>
    public required int DistanceM { get; init; }
    /// <summary>The first approved menu photo.</summary>
    public string? PhotoUrl { get; init; }
}

/// <summary>The `CatererList` response.</summary>
public sealed record CatererListView
{
    /// <summary>The caterers, nearest first.</summary>
    public required IReadOnlyList<CatererCardView> Items { get; init; }
}

/// <summary>The `Caterer` response.</summary>
public sealed record CatererView
{
    /// <summary>The card.</summary>
    public required CatererCardView Card { get; init; }
    /// <summary>The fewest boxes per office order.</summary>
    public required int MinBoxes { get; init; }
    /// <summary>The fewest guests per party.</summary>
    public required int MinGuests { get; init; }
    /// <summary>Approved menu photos only.</summary>
    public required IReadOnlyList<string> PhotoUrls { get; init; }
}
