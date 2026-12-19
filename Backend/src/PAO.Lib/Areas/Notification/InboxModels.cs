using System.Text.Json.Serialization;
using PAO.Lib.Mediator;

namespace PAO.Lib.Areas.Notification;

/// <summary>The two kinds of inbox entry (C75).</summary>
public static class InboxKind
{
    /// <summary>A personal offer with its own code.</summary>
    public const string Offer = "offer";
    /// <summary>A message from the PAO team.</summary>
    public const string Message = "message";

    /// <summary>Reports whether `kind` is one of the two.</summary>
    public static bool IsKind(string? kind) => kind is Offer or Message;
}

/// <summary>Who a campaign goes to (A16).</summary>
public static class CampaignAudience
{
    /// <summary>One customer.</summary>
    public const string One = "one";
    /// <summary>Customers matching the segment rules.</summary>
    public const string Segment = "segment";
    /// <summary>Every customer.</summary>
    public const string All = "all";
}

/// <summary>One entry of the customer's inbox (C75).</summary>
public sealed record InboxMessageView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>`offer` or `message`.</summary>
    public required string Kind { get; init; }
    /// <summary>The title.</summary>
    public required string Title { get; init; }
    /// <summary>The body.</summary>
    public required string Body { get; init; }
    /// <summary>The customer's own code; offers only.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Code { get; init; }
    /// <summary>The discount in percent; offers only.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? DiscountPercent { get; init; }
    /// <summary>The most the offer takes off, in paisa.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public long? DiscountCapPaisa { get; init; }
    /// <summary>When the offer ends.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DateTimeOffset? ExpiresAt { get; init; }
    /// <summary>Whether read.</summary>
    public required bool Read { get; init; }
    /// <summary>When it arrived.</summary>
    public required DateTimeOffset CreatedAt { get; init; }
}

/// <summary>One page of the inbox and how many entries are unread.</summary>
public sealed record InboxListView
{
    /// <summary>The entries, newest first.</summary>
    public required IReadOnlyList<InboxMessageView> Items { get; init; }
    /// <summary>Unread entries of every kind.</summary>
    public required int UnreadCount { get; init; }
    /// <summary>The next page; absent on the last.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? NextCursor { get; init; }
}

/// <summary>
/// What an admin sends (A16); `{first_name}`, `{months_since_last}` and `{area}` in the title
/// or body become each customer's own, from their latest booking.
/// </summary>
public sealed record CampaignInput
{
    /// <summary>`offer` or `message`.</summary>
    public required string Kind { get; init; }
    /// <summary>The title.</summary>
    public required string Title { get; init; }
    /// <summary>The body.</summary>
    public required string Body { get; init; }
    /// <summary>The discount in percent; offers only.</summary>
    public int? DiscountPercent { get; init; }
    /// <summary>The most an offer takes off, in paisa.</summary>
    public long? DiscountCapPaisa { get; init; }
    /// <summary>What each code starts with, for example "EID"; offers only.</summary>
    public string? CodePrefix { get; init; }
    /// <summary>How many days each offer stays usable.</summary>
    public int? OfferDays { get; init; }
    /// <summary>`one`, `segment` or `all`.</summary>
    public required string Audience { get; init; }
    /// <summary>The customer, for `one`.</summary>
    public Guid? CustomerId { get; init; }
    /// <summary>Segment: booked this service.</summary>
    public Guid? ServiceId { get; init; }
    /// <summary>Segment: booked in any of these areas (up to five).</summary>
    public IReadOnlyList<string>? Areas { get; init; }
    /// <summary>Segment: last booking at least this many days ago.</summary>
    public int? IdleDays { get; init; }
    /// <summary>Whether to push it too.</summary>
    public bool Push { get; init; }
    /// <summary>When to send; absent sends at once.</summary>
    public DateTimeOffset? SendAt { get; init; }
    /// <summary>Keep it as a draft: nothing is sent until it is saved without this.</summary>
    public bool Draft { get; init; }
}

/// <summary>A campaign as the admin console lists it.</summary>
public sealed record CampaignView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>What was asked for.</summary>
    public required CampaignInput Input { get; init; }
    /// <summary>`draft`, `scheduled` or `sent`.</summary>
    public required string Status { get; init; }
    /// <summary>How many customers got it.</summary>
    public required int Recipients { get; init; }
    /// <summary>When it was made.</summary>
    public required DateTimeOffset CreatedAt { get; init; }
    /// <summary>When it went out.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DateTimeOffset? SentAt { get; init; }
}

/// <summary>The newest campaigns.</summary>
public sealed record CampaignListView
{
    /// <summary>The campaigns, newest first.</summary>
    public required IReadOnlyList<CampaignView> Items { get; init; }
}

/// <summary>How many customers a campaign would reach, and what one of them would read.</summary>
public sealed record CampaignPreviewView
{
    /// <summary>The customers the audience selects now.</summary>
    public required int Matches { get; init; }
    /// <summary>The first of them, as their inbox would show it; absent when none match.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public CampaignSampleView? Sample { get; init; }
}

/// <summary>One customer's copy of a campaign before it is sent.</summary>
public sealed record CampaignSampleView
{
    /// <summary>The customer's name.</summary>
    public required string Name { get; init; }
    /// <summary>The title with placeholders filled in.</summary>
    public required string Title { get; init; }
    /// <summary>The body with placeholders filled in.</summary>
    public required string Body { get; init; }
    /// <summary>A code like theirs would be; offers only.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Code { get; init; }
    /// <summary>When their offer would end.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DateTimeOffset? ExpiresAt { get; init; }
}

/// <summary>Sends the campaigns whose time has come (the worker's `notification.send_campaigns`); answers how many.</summary>
public sealed record SendDueCampaigns : IRequest<int>;
