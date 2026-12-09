using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.Lib.Areas.Booking;

namespace PAO.Core.Areas.Booking.Repositories;

/// <summary>The demand figures of the admin insights, read straight from `booking.bookings` (ADR-0054).</summary>
public sealed class BookingInsightQueries(PaoDbContext db)
{
    /// <summary>How many of the busiest areas the insights list.</summary>
    public const int AreaCount = 8;

    /// <summary>Requests per service and jobs done in [dayStart, dayEnd); hours and areas since `weekStart`.</summary>
    public async Task<BookingInsights> Read(DateTimeOffset dayStart, DateTimeOffset dayEnd, DateTimeOffset weekStart, CancellationToken cancellationToken)
    {
        var services = await db.Database.SqlQuery<ServiceRow>($"""
            SELECT service_id AS "ServiceId", count(*)::int AS "Requested",
                count(*) FILTER (WHERE status IN ('timed_out', 'rejected'))::int AS "Missed"
            FROM booking.bookings WHERE created_at >= {dayStart} AND created_at < {dayEnd}
            GROUP BY service_id
            """).ToListAsync(cancellationToken);
        // Dhaka has no daylight saving, so a fixed six hours gives its clock hour.
        var hours = await db.Database.SqlQuery<HourRow>($"""
            SELECT extract(hour FROM (created_at AT TIME ZONE 'UTC') + interval '6 hours')::int AS "Hour", count(*)::int AS "Count"
            FROM booking.bookings WHERE created_at >= {weekStart} AND created_at < {dayEnd}
            GROUP BY 1
            """).ToListAsync(cancellationToken);
        var areas = await db.Database.SqlQuery<AreaRow>($"""
            SELECT address_area AS "Area", count(*)::int AS "Count"
            FROM booking.bookings WHERE created_at >= {weekStart} AND created_at < {dayEnd} AND address_area <> ''
            GROUP BY address_area ORDER BY count(*) DESC, address_area LIMIT {AreaCount}
            """).ToListAsync(cancellationToken);
        var jobs = await db.Database.SqlQuery<JobRow>($"""
            SELECT provider_id AS "ProviderId", count(*)::int AS "Count"
            FROM booking.bookings WHERE status = 'completed' AND completed_at >= {dayStart} AND completed_at < {dayEnd}
            GROUP BY provider_id
            """).ToListAsync(cancellationToken);
        var perHour = new int[24];
        foreach (var h in hours)
        {
            perHour[h.Hour] = h.Count;
        }
        return new BookingInsights
        {
            Services = [.. services.Select(s => new ServiceDemand(s.ServiceId, s.Requested, s.Missed))],
            Hours = perHour,
            Areas = [.. areas.Select(a => new AreaDemand(a.Area, a.Count))],
            JobsDone = jobs.ToDictionary(j => j.ProviderId, j => j.Count),
        };
    }

    private sealed class ServiceRow
    {
        public Guid ServiceId { get; init; }
        public int Requested { get; init; }
        public int Missed { get; init; }
    }

    private sealed class HourRow
    {
        public int Hour { get; init; }
        public int Count { get; init; }
    }

    private sealed class AreaRow
    {
        public string Area { get; init; } = string.Empty;
        public int Count { get; init; }
    }

    private sealed class JobRow
    {
        public Guid ProviderId { get; init; }
        public int Count { get; init; }
    }
}
