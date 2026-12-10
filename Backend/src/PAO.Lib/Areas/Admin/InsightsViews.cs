using PAO.Lib.Common;

namespace PAO.Lib.Areas.Admin;

/// <summary>The `Insights` panel (A18, ADR-0054): today's demand, supply, busy hours and areas.</summary>
public sealed record InsightsView
{
    /// <summary>Today's headline numbers.</summary>
    public required InsightsTodayView Today { get; init; }
    /// <summary>Requests per Dhaka hour 0–23 over the last seven days.</summary>
    public required IReadOnlyList<int> BusyHours { get; init; }
    /// <summary>Every service with its partners and today's requests.</summary>
    public required IReadOnlyList<ServiceInsightView> Services { get; init; }
    /// <summary>The busiest areas this week against the partners covering them.</summary>
    public required IReadOnlyList<AreaInsightView> Areas { get; init; }
    /// <summary>The partners online longest today.</summary>
    public required IReadOnlyList<OnlineInsightView> Online { get; init; }
    /// <summary>When the figures were read, ISO 8601.</summary>
    public required string GeneratedAt { get; init; }
}

/// <summary>Today's headline numbers.</summary>
public sealed record InsightsTodayView
{
    /// <summary>Requests made today.</summary>
    public required int Requested { get; init; }
    /// <summary>Jobs completed today.</summary>
    public required int Completed { get; init; }
    /// <summary>Requests today that no partner took (declined or timed out).</summary>
    public required int Missed { get; init; }
    /// <summary>Verified partners online now.</summary>
    public required int OnlineNow { get; init; }
    /// <summary>Average time online today among partners who went online, in seconds.</summary>
    public required int AverageOnlineSeconds { get; init; }
}

/// <summary>One service: who offers it and today's requests.</summary>
public sealed record ServiceInsightView
{
    /// <summary>The service id.</summary>
    public required Guid ServiceId { get; init; }
    /// <summary>The service name.</summary>
    public required Text Name { get; init; }
    /// <summary>Verified, active partners offering it.</summary>
    public required int Providers { get; init; }
    /// <summary>Requests today.</summary>
    public required int Today { get; init; }
    /// <summary>Requests today that no partner took.</summary>
    public required int Missed { get; init; }
}

/// <summary>One area: requests this week against the partners whose working area covers it.</summary>
public sealed record AreaInsightView
{
    /// <summary>The area as customers' addresses name it.</summary>
    public required string Area { get; init; }
    /// <summary>Partners covering it; 0 when the map does not know the area.</summary>
    public required int Providers { get; init; }
    /// <summary>Requests over the last seven days.</summary>
    public required int Requests { get; init; }
    /// <summary>Whether demand outruns supply there.</summary>
    public required bool Short { get; init; }
}

/// <summary>One partner's time online today.</summary>
public sealed record OnlineInsightView
{
    /// <summary>The partner id.</summary>
    public required Guid ProviderId { get; init; }
    /// <summary>The name.</summary>
    public required string Name { get; init; }
    /// <summary>Seconds online today.</summary>
    public required int Seconds { get; init; }
    /// <summary>Jobs completed today.</summary>
    public required int Jobs { get; init; }
}
