using System.Globalization;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using PAO.EF.Notification;
using PAO.Lib.Areas.Notification;

namespace PAO.Core.Areas.Notification.Services;

/// <summary>One customer a campaign reaches, with their latest booking for the placeholders.</summary>
public sealed record CampaignTarget(Guid Id, string Name, DateTimeOffset? Last = null, string? Area = null);

/// <summary>What makes a campaign valid and how each customer's copy is written (A16, ADR-0049).</summary>
public static partial class CampaignRules
{
    /// <summary>The prefix of codes when the admin gives none.</summary>
    public const string DefaultPrefix = "PAO";

    /// <summary>Saved but not to be sent yet.</summary>
    public const string Draft = "draft";

    /// <summary>Waiting for its send time.</summary>
    public const string Scheduled = "scheduled";

    /// <summary>How long an offer lasts when the admin gives no number of days.</summary>
    public const int DefaultOfferDays = 14;

    // No 0/O or 1/I, so a code read out over the phone is not misheard.
    private const string CodeLetters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    /// <summary>Checks lengths, the offer fields against the kind and the rules against the audience.</summary>
    public static bool IsValid(CampaignInput c) =>
        InboxKind.IsKind(c.Kind)
        && Fits(c.Title, 80) && Fits(c.Body, 500)
        && (c.Kind == InboxKind.Offer ? OfferIsValid(c) : c.DiscountPercent is null && c.DiscountCapPaisa is null && c.CodePrefix is null && c.OfferDays is null)
        && AudienceIsValid(c);

    /// <summary>
    /// `text` with `{first_name}`, `{months_since_last}` and `{area}` filled in for `to`; a value
    /// the customer has no booking for is left out and the spaces tidied.
    /// </summary>
    public static string Personalise(string text, CampaignTarget to, DateTimeOffset now)
    {
        // A booking from last week still reads "1 months ago" rather than "0".
        var months = to.Last is { } last ? Math.Max(1, (int)((now - last).TotalDays / 30)).ToString(CultureInfo.InvariantCulture) : string.Empty;
        var filled = text
            .Replace("{first_name}", to.Name.Trim().Split(' ', 2)[0], StringComparison.Ordinal)
            .Replace("{months_since_last}", months, StringComparison.Ordinal)
            .Replace("{area}", to.Area?.Trim() ?? string.Empty, StringComparison.Ordinal);
        return Spaces().Replace(filled, " ").Trim();
    }

    /// <summary>A fresh code such as "EID-7KQ2M9XA": 32^8 choices keep a clash out of reach.</summary>
    public static string NewCode(string? prefix) => $"{prefix ?? DefaultPrefix}-{RandomNumberGenerator.GetString(CodeLetters, 8)}";

    /// <summary>A campaign row from the admin's input; a missing send time means now.</summary>
    public static CampaignRecord Record(CampaignInput c, Guid id, Guid admin, DateTimeOffset now) => new()
    {
        Id = id,
        Kind = c.Kind,
        Title = c.Title.Trim(),
        Body = c.Body.Trim(),
        DiscountPercent = c.DiscountPercent,
        DiscountCapPaisa = c.DiscountCapPaisa,
        CodePrefix = c.Kind == InboxKind.Offer ? c.CodePrefix ?? DefaultPrefix : null,
        OfferDays = c.Kind == InboxKind.Offer ? c.OfferDays ?? DefaultOfferDays : null,
        Audience = c.Audience,
        CustomerId = c.CustomerId,
        ServiceId = c.ServiceId,
        Areas = [.. (c.Areas ?? []).Select(a => a.Trim())],
        IdleDays = c.IdleDays,
        Push = c.Push,
        SendAt = c.SendAt is { } at && at > now ? at : now,
        Status = c.Draft ? Draft : Scheduled,
        CreatedBy = admin,
        CreatedAt = now,
    };

    /// <summary>One customer's copy of a campaign, with their placeholders filled in and their own code.</summary>
    public static InboxMessageRecord Message(CampaignRecord c, Guid id, CampaignTarget to, DateTimeOffset now) => new()
    {
        Id = id,
        RecipientId = to.Id,
        CampaignId = c.Id,
        Kind = c.Kind,
        Title = Personalise(c.Title, to, now),
        Body = Personalise(c.Body, to, now),
        Code = c.Kind == InboxKind.Offer ? NewCode(c.CodePrefix) : null,
        DiscountPercent = c.DiscountPercent,
        DiscountCapPaisa = c.DiscountCapPaisa,
        ExpiresAt = c.OfferDays is { } days ? now.AddDays(days) : null,
        CreatedAt = now,
    };

    /// <summary>The admin's input back from a stored campaign.</summary>
    public static CampaignView View(CampaignRecord c) => new()
    {
        Id = c.Id,
        Input = new CampaignInput
        {
            Kind = c.Kind,
            Title = c.Title,
            Body = c.Body,
            DiscountPercent = c.DiscountPercent,
            DiscountCapPaisa = c.DiscountCapPaisa,
            CodePrefix = c.CodePrefix,
            OfferDays = c.OfferDays,
            Audience = c.Audience,
            CustomerId = c.CustomerId,
            ServiceId = c.ServiceId,
            Areas = c.Areas,
            IdleDays = c.IdleDays,
            Push = c.Push,
            SendAt = c.SendAt,
            Draft = c.Status == Draft,
        },
        Status = c.Status,
        Recipients = c.Recipients,
        CreatedAt = c.CreatedAt,
        SentAt = c.SentAt,
    };

    private static bool Fits(string text, int max) => text.Trim().Length is > 0 && text.Trim().Length <= max;

    private static bool OfferIsValid(CampaignInput c) =>
        c.DiscountPercent is >= 1 and <= 90
        && c.DiscountCapPaisa is null or > 0
        && (c.CodePrefix is null || Prefix().IsMatch(c.CodePrefix))
        && c.OfferDays is null or (>= 1 and <= 365);

    private static bool AudienceIsValid(CampaignInput c) => c.Audience switch
    {
        CampaignAudience.One => c.CustomerId is not null && NoRules(c),
        CampaignAudience.Segment => c.CustomerId is null && (c.ServiceId is not null || c.Areas is { Count: > 0 } || c.IdleDays is not null)
            && AreasAreValid(c.Areas) && c.IdleDays is null or (>= 1 and <= 3650),
        CampaignAudience.All => c.CustomerId is null && NoRules(c),
        _ => false,
    };

    private static bool NoRules(CampaignInput c) => c.ServiceId is null && c.Areas is null or { Count: 0 } && c.IdleDays is null;

    private static bool AreasAreValid(IReadOnlyList<string>? areas) =>
        areas is null || (areas.Count <= 5 && areas.All(a => Fits(a, 80)));

    [GeneratedRegex("^[A-Z0-9]{2,8}$")]
    private static partial Regex Prefix();

    [GeneratedRegex(@"\s{2,}")]
    private static partial Regex Spaces();
}
