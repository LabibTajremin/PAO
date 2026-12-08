using FluentValidation;
using PAO.Core.Areas.Booking.Services;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Common;
using PAO.Lib.Errors;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Booking.Features.Discovery.Queries;

/// <summary>Caterers that deliver to the customer for an office lunch or a party (C72; ADR-0051).</summary>
public sealed record FindCaterers(Guid CustomerId, CatererQuery Input) : IQuery<CatererListView>;

/// <summary>One caterer with the minimums and every approved menu photo (C73).</summary>
public sealed record GetCaterer(Guid CustomerId, Guid ProviderId, CatererQuery Input) : IQuery<CatererView>;

/// <summary>The rules of a <see cref="CatererQuery"/>.</summary>
public static class CatererQueryRules
{
    private static readonly string?[] Types = [null, "office", "party"];

    /// <summary>Throws `booking.invalid` without a point or saved address, a known type (when `needType`, any) or a weekday.</summary>
    public static void Check(CatererQuery q, bool needType)
    {
        if ((q.AddressId is null && (q.Lat is null || q.Lng is null)) || !Types.Contains(q.Type) || (needType && q.Type is null) || q.Day is < 0 or > 6)
        {
            throw new DomainException(BookingReasons.Invalid);
        }
    }
}

/// <summary>Checks <see cref="FindCaterers"/>: the list needs office or party.</summary>
public sealed class FindCaterersValidator : AbstractValidator<FindCaterers>
{
    /// <summary>The query rules with a type.</summary>
    public FindCaterersValidator() => RuleFor(r => r.Input).Custom((q, _) => CatererQueryRules.Check(q, true));
}

/// <summary>Checks <see cref="GetCaterer"/>.</summary>
public sealed class GetCatererValidator : AbstractValidator<GetCaterer>
{
    /// <summary>The query rules.</summary>
    public GetCatererValidator() => RuleFor(r => r.Input).Custom((q, _) => CatererQueryRules.Check(q, false));
}

/// <summary>Answers <see cref="FindCaterers"/> and <see cref="GetCaterer"/>.</summary>
public sealed class CatererHandlers(BookingPricing pricing, BookingPeers peers) :
    IRequestHandler<FindCaterers, CatererListView>, IRequestHandler<GetCaterer, CatererView>
{
    /// <summary>The farthest a caterer may deliver (M38).</summary>
    public const int MaxRadiusM = 15_000;

    /// <inheritdoc />
    public async Task<CatererListView> Handle(FindCaterers request, CancellationToken cancellationToken)
    {
        var found = await Reachable(request.CustomerId, request.Input, cancellationToken);
        var photos = await peers.MenuPhotos([.. found.Select(f => f.Merchant.ProviderId)], cancellationToken);
        var cards = new List<CatererCardView>(found.Count);
        foreach (var (merchant, setup) in found)
        {
            var first = photos.GetValueOrDefault(merchant.ProviderId)?.FirstOrDefault();
            cards.Add(Card(merchant, setup, first is { } m ? await peers.PhotoUrl(request.CustomerId, m, cancellationToken) : null));
        }
        return new CatererListView { Items = cards };
    }

    /// <inheritdoc />
    public async Task<CatererView> Handle(GetCaterer request, CancellationToken cancellationToken)
    {
        var found = await Reachable(request.CustomerId, request.Input, cancellationToken);
        var (merchant, setup) = found.Find(f => f.Merchant.ProviderId == request.ProviderId);
        if (merchant is null)
        {
            throw new DomainException(BookingReasons.NotFound);
        }
        var urls = new List<string>();
        foreach (var media in (await peers.MenuPhotos([merchant.ProviderId], cancellationToken)).GetValueOrDefault(merchant.ProviderId, []))
        {
            urls.AddRange(await peers.PhotoUrl(request.CustomerId, media, cancellationToken) is { } url ? [url] : []);
        }
        return new CatererView { Card = Card(merchant, setup, urls.FirstOrDefault()), MinBoxes = setup.MinBoxes, MinGuests = setup.MinGuests, PhotoUrls = urls };
    }

    /// <summary>
    /// Online, verified partners of the service whose setup matches and whose own radius
    /// reaches the customer, nearest first.
    /// </summary>
    private async Task<List<(NearbyMerchant Merchant, CatererSetupView Setup)>> Reachable(Guid customerId, CatererQuery q, CancellationToken cancellationToken)
    {
        var service = await pricing.Findable(q.ServiceId, cancellationToken);
        var at = q.AddressId is { } a
            ? (await peers.Address(customerId, a, cancellationToken)).Location
            : new GeoPoint { Lat = q.Lat!.Value, Lng = q.Lng!.Value };
        await pricing.Covered(at, cancellationToken);
        var near = await peers.FindNearby(new NearbyQuery
        {
            ServiceId = service.Id,
            Point = at,
            RadiusM = MaxRadiusM,
            WomenProvidersOnly = service.WomenProvidersOnly,
            Sort = "distance",
            Limit = 100,
        }, cancellationToken);
        var setups = await peers.CatererSetups([.. near.Select(n => n.ProviderId)], cancellationToken);
        return [.. near
            .Where(n => setups.TryGetValue(n.ProviderId, out var s) && Matches(s, q) && n.DistanceM <= s.RadiusKm * 1000d)
            .OrderBy(n => n.DistanceM)
            .Select(n => (n, setups[n.ProviderId]))];
    }

    private static bool Matches(CatererSetupView s, CatererQuery q) =>
        (q.Type is null || (q.Type == "office" ? s.Office : s.Party)) && (q.Day is not { } day || s.Days.Contains(day));

    private static CatererCardView Card(NearbyMerchant n, CatererSetupView s, string? photo) => new()
    {
        Id = n.ProviderId,
        Name = n.Name,
        Rating = n.Rating,
        RatingCount = n.RatingCount,
        Office = s.Office,
        Party = s.Party,
        Days = s.Days,
        RadiusKm = s.RadiusKm,
        DistanceM = (int)Math.Truncate(n.DistanceM),
        PhotoUrl = photo,
    };
}
