using System.Security.Cryptography;
using System.Text.RegularExpressions;
using PAO.EF.Notification;
using PAO.Lib.Areas.Notification;

namespace PAO.Core.Areas.Notification.Services;

/// <summary>What makes a campaign valid and how each customer's copy is written (A16, ADR-0049).</summary>
public static partial class CampaignRules
{
    /// <summary>The prefix of codes when the admin gives none.</summary>
    public const string DefaultPrefix = "PAO";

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

    /// <summary>`text` with `{first_name}` replaced by the first word of `name`, spaces tidied when there is none.</summary>
    public static string Personalise(string text, string name)
    {
        var first = name.Trim().Split(' ', 2)[0];
        return Spaces().Replace(text.Replace("{first_name}", first, StringComparison.Ordinal), " ").Trim();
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
        Area = c.Area?.Trim(),
        IdleDays = c.IdleDays,
        Push = c.Push,
        SendAt = c.SendAt is { } at && at > now ? at : now,
        Status = "scheduled",
        CreatedBy = admin,
        CreatedAt = now,
    };

    /// <summary>One customer's copy of a campaign, with their name filled in and their own code.</summary>
    public static InboxMessageRecord Message(CampaignRecord c, Guid id, Guid customer, string name, DateTimeOffset now) => new()
    {
        Id = id,
        RecipientId = customer,
        CampaignId = c.Id,
        Kind = c.Kind,
        Title = Personalise(c.Title, name),
        Body = Personalise(c.Body, name),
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
            Area = c.Area,
            IdleDays = c.IdleDays,
            Push = c.Push,
            SendAt = c.SendAt,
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
        CampaignAudience.One => c.CustomerId is not null && c.ServiceId is null && c.Area is null && c.IdleDays is null,
        CampaignAudience.Segment => c.CustomerId is null && (c.ServiceId is not null || !string.IsNullOrWhiteSpace(c.Area) || c.IdleDays is not null)
            && (c.Area is null || c.Area.Length <= 80) && c.IdleDays is null or (>= 1 and <= 3650),
        CampaignAudience.All => c.CustomerId is null && c.ServiceId is null && c.Area is null && c.IdleDays is null,
        _ => false,
    };

    [GeneratedRegex("^[A-Z0-9]{2,8}$")]
    private static partial Regex Prefix();

    [GeneratedRegex(@"\s{2,}")]
    private static partial Regex Spaces();
}
