using PAO.Lib.Areas.Admin;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Areas.Merchant;

namespace PAO.Core.Areas.Admin.Services;

/// <summary>Turns the areas' raw figures into the A18 panel (ADR-0054).</summary>
public static class InsightsBuilder
{
    /// <summary>How many partners the online list shows.</summary>
    public const int OnlineShown = 10;

    /// <summary>An area is short when it has more than this many weekly requests per covering partner.</summary>
    public const int ShortRatio = 3;

    /// <summary>Today's numbers and the per-service rows.</summary>
    public static (InsightsTodayView Today, IReadOnlyList<ServiceInsightView> Services) Demand(
        BookingInsights bookings, MerchantInsights merchants, IReadOnlyList<CatalogService> catalog)
    {
        var demand = bookings.Services.ToDictionary(s => s.ServiceId);
        var supply = merchants.Offers.GroupBy(o => o.ServiceId).ToDictionary(g => g.Key, g => g.Select(o => o.MerchantId).Distinct().Count());
        var online = merchants.Online.Where(o => o.Seconds > 0).ToList();
        var today = new InsightsTodayView
        {
            Requested = bookings.Services.Sum(s => s.Requested),
            Completed = bookings.JobsDone.Values.Sum(),
            Missed = bookings.Services.Sum(s => s.Missed),
            OnlineNow = merchants.OnlineNow,
            AverageOnlineSeconds = online.Count == 0 ? 0 : (int)online.Average(o => o.Seconds),
        };
        var services = catalog.Select(s => new ServiceInsightView
        {
            ServiceId = s.Id,
            Name = s.Name,
            Providers = supply.GetValueOrDefault(s.Id),
            Today = demand.TryGetValue(s.Id, out var d) ? d.Requested : 0,
            Missed = d?.Missed ?? 0,
        }).OrderByDescending(s => s.Providers).ThenByDescending(s => s.Today).ThenBy(s => s.Name.En, StringComparer.Ordinal).ToList();
        return (today, services);
    }

    /// <summary>The partners online longest today, with the jobs each finished.</summary>
    public static IReadOnlyList<OnlineInsightView> Online(BookingInsights bookings, MerchantInsights merchants) =>
        [.. merchants.Online.Take(OnlineShown).Select(o => new OnlineInsightView
        {
            ProviderId = o.MerchantId,
            Name = o.Name,
            Seconds = o.Seconds,
            Jobs = bookings.JobsDone.GetValueOrDefault(o.MerchantId),
        })];

    /// <summary>One area row; `providers` is null when the map does not know the area.</summary>
    public static AreaInsightView Area(AreaDemand demand, int? providers) => new()
    {
        Area = demand.Area,
        Providers = providers ?? 0,
        Requests = demand.Requests,
        Short = demand.Requests > (providers ?? 0) * ShortRatio,
    };
}
