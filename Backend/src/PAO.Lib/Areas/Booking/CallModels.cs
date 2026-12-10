namespace PAO.Lib.Areas.Booking;

/// <summary>The states of a call (ADR-0053).</summary>
public static class CallStatus
{
    /// <summary>The callee has not answered yet.</summary>
    public const string Ringing = "ringing";
    /// <summary>Both sides are in the room.</summary>
    public const string Answered = "answered";
    /// <summary>An answered call that one side hung up.</summary>
    public const string Ended = "ended";
    /// <summary>The caller gave up before an answer.</summary>
    public const string Missed = "missed";
    /// <summary>The callee refused it.</summary>
    public const string Declined = "declined";
}

/// <summary>The other side calls you about a booking; `To` is the side that rings.</summary>
public sealed record CallStarted() : BookingEvent(BookingEvents.CallStarted)
{
    /// <summary>The call id.</summary>
    public required Guid CallId { get; init; }
    /// <summary>`customer` or `provider`: the side being called.</summary>
    public required string To { get; init; }
}

/// <summary>A call rang out unanswered; `To` is the side that missed it.</summary>
public sealed record CallMissed() : BookingEvent(BookingEvents.CallMissed)
{
    /// <summary>The call id.</summary>
    public required Guid CallId { get; init; }
    /// <summary>`customer` or `provider`: the side that missed it.</summary>
    public required string To { get; init; }
}

/// <summary>One call of a booking's call log.</summary>
public sealed record CallView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>The booking.</summary>
    public required Guid BookingId { get; init; }
    /// <summary>`customer` or `provider`: who called.</summary>
    public required string CallerSide { get; init; }
    /// <summary>One of <see cref="CallStatus"/>.</summary>
    public required string Status { get; init; }
    /// <summary>When it started ringing.</summary>
    public required DateTimeOffset StartedAt { get; init; }
    /// <summary>When it was answered.</summary>
    public DateTimeOffset? AnsweredAt { get; init; }
    /// <summary>When it ended.</summary>
    public DateTimeOffset? EndedAt { get; init; }
}

/// <summary>A call and what this side needs to join its room.</summary>
public sealed record CallSessionView
{
    /// <summary>The call; not named `call`, which the Dart client's copyWith already uses.</summary>
    public required CallView Details { get; init; }
    /// <summary>The LiveKit server address.</summary>
    public required string Url { get; init; }
    /// <summary>The access token for this side, valid for this call's room only.</summary>
    public required string Token { get; init; }
}

/// <summary>A booking's calls, newest first.</summary>
public sealed record CallListView
{
    /// <summary>The calls.</summary>
    public required IReadOnlyList<CallView> Items { get; init; }
}
