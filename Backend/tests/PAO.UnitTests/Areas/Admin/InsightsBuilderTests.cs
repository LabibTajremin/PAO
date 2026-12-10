using PAO.Core.Areas.Admin.Services;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Common;

namespace PAO.UnitTests.Areas.Admin;

public sealed class InsightsBuilderTests
{
    private static readonly Guid Plumber = Guid.NewGuid();
    private static readonly Guid Cleaner = Guid.NewGuid();

    private static CatalogService Service(Guid id, string name) => new()
    {
        Id = id,
        CategoryId = Guid.NewGuid(),
        Name = new Text { En = name, Bn = name },
        Model = "fixed",
        RequiredLevel = 1,
        SearchRadiusM = 5000,
        WomenProvidersOnly = false,
        RequiresLevel2 = false,
        Level2Checklist = [],
        Published = true,
    };

    private static BookingInsights Bookings(params ServiceDemand[] services) =>
        new() { Services = services, Hours = new int[24], Areas = [], JobsDone = new Dictionary<Guid, int>() };

    [Fact]
    public void A_quiet_day_has_no_average_and_lists_busy_services_first()
    {
        var a = Guid.NewGuid();
        var merchants = new MerchantInsights { Offers = [new(a, Plumber), new(a, Plumber)], OnlineNow = 0, Online = [new(a, "Rahim", 0)] };
        var (today, services) = InsightsBuilder.Demand(Bookings(new ServiceDemand(Cleaner, 3, 1)), merchants, [Service(Cleaner, "Cleaning"), Service(Plumber, "Plumbing")]);
        Assert.Equal((3, 0, 1, 0, 0), (today.Requested, today.Completed, today.Missed, today.OnlineNow, today.AverageOnlineSeconds));
        Assert.Equal([(Plumber, 1, 0, 0), (Cleaner, 0, 3, 1)], services.Select(s => (s.ServiceId, s.Providers, s.Today, s.Missed)));
        Assert.Equal(0, InsightsBuilder.Online(Bookings(), merchants).Single().Jobs);
    }

    [Fact]
    public void An_area_the_map_does_not_know_has_no_partners_and_is_short()
    {
        var unknown = InsightsBuilder.Area(new AreaDemand("Keraniganj", 1), null);
        Assert.Equal((0, 1, true), (unknown.Providers, unknown.Requests, unknown.Short));
        Assert.False(InsightsBuilder.Area(new AreaDemand("Banani", 3), 1).Short);
        Assert.True(InsightsBuilder.Area(new AreaDemand("Mirpur", 4), 1).Short);
    }
}
