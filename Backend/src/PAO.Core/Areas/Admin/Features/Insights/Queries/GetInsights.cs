using FluentValidation;
using PAO.Core.Areas.Admin.Services;
using PAO.Infrastructure.Data;
using PAO.Infrastructure.Redis;
using PAO.Lib.Areas.Admin;
using PAO.Lib.Common;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Admin.Features.Insights.Queries;

/// <summary>The insights panel (A18, ADR-0054), cached for a minute under `cache:insights` like the dashboard.</summary>
public sealed record GetInsights : IQuery<InsightsView>;

/// <summary>Checks <see cref="GetInsights"/>.</summary>
public sealed class GetInsightsValidator : AbstractValidator<GetInsights>
{
    /// <summary>Nothing to check.</summary>
    public GetInsightsValidator() => RuleFor(r => r).NotNull();
}

/// <summary>Answers <see cref="GetInsights"/> from the Booking, Merchant, Catalog and Customer areas.</summary>
public sealed class GetInsightsHandler(AdminPeers peers, JsonCache cache, RedisKeys keys, IClock clock, ILogger<GetInsightsHandler> logger)
    : IRequestHandler<GetInsights, InsightsView>
{
    private static readonly TimeSpan Ttl = TimeSpan.FromMinutes(1);

    /// <inheritdoc />
    public async Task<InsightsView> Handle(GetInsights request, CancellationToken cancellationToken)
    {
        var key = keys.Key("cache", "insights");
        try
        {
            if (await cache.Get<InsightsView>(key) is { } cached)
            {
                return cached;
            }
        }
        catch (Exception error) when (error is not OperationCanceledException)
        {
            logger.LogWarning(error, "insights cache read failed");
        }
        var view = await Build(cancellationToken);
        try
        {
            await cache.Set(key, view, Ttl);
        }
        catch (Exception error) when (error is not OperationCanceledException)
        {
            logger.LogWarning(error, "insights cache write failed");
        }
        return view;
    }

    private async Task<InsightsView> Build(CancellationToken cancellationToken)
    {
        var now = clock.Now.ToOffset(DhakaTime.Offset);
        var day = DateOnly.FromDateTime(now.DateTime);
        // Npgsql writes only UTC instants, so the Dhaka midnight goes in as UTC.
        var dayStart = new DateTimeOffset(day.ToDateTime(TimeOnly.MinValue), DhakaTime.Offset).ToUniversalTime();
        var bookings = await peers.Bookings.Insights(dayStart, dayStart.AddDays(1), dayStart.AddDays(-6), cancellationToken);
        var merchants = await peers.Merchants.Insights(day, cancellationToken);
        var (today, services) = InsightsBuilder.Demand(bookings, merchants, await peers.Catalog.ListServices(cancellationToken));
        var areas = new List<AreaInsightView>();
        foreach (var demand in bookings.Areas)
        {
            var at = await peers.Customers.FindArea(demand.Area, cancellationToken);
            areas.Add(InsightsBuilder.Area(demand, at is null ? null : await peers.Merchants.CountCovering(at, cancellationToken)));
        }
        return new InsightsView
        {
            Today = today,
            BusyHours = bookings.Hours,
            Services = services,
            Areas = areas,
            Online = InsightsBuilder.Online(bookings, merchants),
            GeneratedAt = IsoTime.Format(clock.Now),
        };
    }
}
