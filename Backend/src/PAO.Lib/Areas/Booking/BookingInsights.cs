namespace PAO.Lib.Areas.Booking;

/// <summary>Requests for one service on the day asked; missed ones no provider took.</summary>
public sealed record ServiceDemand(Guid ServiceId, int Requested, int Missed);

/// <summary>Requests from one area over the week asked.</summary>
public sealed record AreaDemand(string Area, int Requests);

/// <summary>The demand side of the admin insights (ADR-0054).</summary>
public sealed record BookingInsights
{
    /// <summary>Requests per service made on the day.</summary>
    public required IReadOnlyList<ServiceDemand> Services { get; init; }
    /// <summary>Requests per Dhaka hour 0–23 over the week.</summary>
    public required IReadOnlyList<int> Hours { get; init; }
    /// <summary>The busiest areas over the week, most requests first.</summary>
    public required IReadOnlyList<AreaDemand> Areas { get; init; }
    /// <summary>Jobs each provider completed on the day.</summary>
    public required IReadOnlyDictionary<Guid, int> JobsDone { get; init; }
}
