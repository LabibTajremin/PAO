namespace PAO.Lib.Areas.Merchant;

/// <summary>A verified, active merchant offering a service.</summary>
public sealed record MerchantOffer(Guid MerchantId, Guid ServiceId);

/// <summary>How long a merchant was online on one Dhaka day.</summary>
public sealed record OnlineTime(Guid MerchantId, string Name, int Seconds);

/// <summary>The supply side of the admin insights (ADR-0054).</summary>
public sealed record MerchantInsights
{
    /// <summary>Every service each verified, active merchant offers.</summary>
    public required IReadOnlyList<MerchantOffer> Offers { get; init; }
    /// <summary>How many of them are online now.</summary>
    public required int OnlineNow { get; init; }
    /// <summary>Time online on the day asked, longest first.</summary>
    public required IReadOnlyList<OnlineTime> Online { get; init; }
}
