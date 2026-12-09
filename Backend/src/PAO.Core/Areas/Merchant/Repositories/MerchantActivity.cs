using Microsoft.EntityFrameworkCore;
using PAO.Core.Areas.Merchant.Services;
using PAO.EF;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Common;

namespace PAO.Core.Areas.Merchant.Repositories;

/// <summary>`provider.online_days` and the supply figures of the admin insights (ADR-0054).</summary>
public sealed class MerchantActivity(PaoDbContext db)
{
    /// <summary>
    /// Records that the merchant was seen online at `now`. A beat adds the time since the
    /// last one, capped at two intervals so a phone that slept never counts as online;
    /// going online only starts the count.
    /// </summary>
    public Task Seen(Guid id, DateTimeOffset now, bool start, CancellationToken cancellationToken)
    {
        var day = DayOf(now);
        var cap = start ? 0 : MerchantRules.HeartbeatEverySeconds * 2;
        return db.Database.ExecuteSqlAsync($"""
            INSERT INTO provider.online_days (provider_id, day, seconds, last_seen) VALUES ({id}, {day}, 0, {now})
            ON CONFLICT (provider_id, day) DO UPDATE SET
                seconds = provider.online_days.seconds
                    + LEAST(GREATEST(extract(epoch FROM EXCLUDED.last_seen - provider.online_days.last_seen), 0), {cap})::int,
                last_seen = EXCLUDED.last_seen
            """, cancellationToken);
    }

    /// <summary>Every service each verified, active merchant offers.</summary>
    public async Task<IReadOnlyList<MerchantOffer>> Offers(CancellationToken cancellationToken) =>
        [.. (await db.Database.SqlQuery<OfferRow>($"""
            SELECT s.provider_id AS "MerchantId", s.service_id AS "ServiceId"
            FROM provider.provider_services s JOIN provider.providers p ON p.id = s.provider_id
            WHERE p.account_status = 'active' AND p.level >= 1
            """).ToListAsync(cancellationToken)).Select(r => new MerchantOffer(r.MerchantId, r.ServiceId))];

    /// <summary>Time online on `day`, longest first.</summary>
    public async Task<IReadOnlyList<OnlineTime>> Online(DateOnly day, CancellationToken cancellationToken) =>
        [.. (await db.Database.SqlQuery<OnlineRow>($"""
            SELECT d.provider_id AS "MerchantId", p.full_name AS "Name", d.seconds AS "Seconds"
            FROM provider.online_days d JOIN provider.providers p ON p.id = d.provider_id
            WHERE d.day = {day} ORDER BY d.seconds DESC, p.full_name
            """).ToListAsync(cancellationToken)).Select(r => new OnlineTime(r.MerchantId, r.Name, r.Seconds))];

    /// <summary>Verified, active merchants whose working area covers `at`.</summary>
    public Task<int> Covering(GeoPoint at, CancellationToken cancellationToken) => db.Database.SqlQuery<int>($"""
        SELECT count(*)::int AS "Value" FROM provider.providers
        WHERE account_status = 'active' AND level >= 1 AND home_base IS NOT NULL
          AND ST_DWithin(home_base, ST_SetSRID(ST_MakePoint({at.Lng}, {at.Lat}), 4326)::geography, working_radius_m)
        """).SingleAsync(cancellationToken);

    /// <summary>The Dhaka calendar day of `at`.</summary>
    public static DateOnly DayOf(DateTimeOffset at) => DateOnly.FromDateTime(at.ToOffset(DhakaTime.Offset).DateTime);

    private sealed class OfferRow
    {
        public Guid MerchantId { get; init; }
        public Guid ServiceId { get; init; }
    }

    private sealed class OnlineRow
    {
        public Guid MerchantId { get; init; }
        public string Name { get; init; } = string.Empty;
        public int Seconds { get; init; }
    }
}
