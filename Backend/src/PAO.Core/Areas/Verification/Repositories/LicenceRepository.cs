using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Verification;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Verification;

namespace PAO.Core.Areas.Verification.Repositories;

/// <summary>Reads and writes `verification.licences` (ADR-0050).</summary>
public sealed class LicenceRepository(PaoDbContext db, IClock clock)
{
    /// <summary>The partner's licences.</summary>
    public Task<List<LicenceRecord>> Of(Guid providerId, CancellationToken cancellationToken) =>
        db.Set<LicenceRecord>().AsNoTracking().Where(l => l.ProviderId == providerId).ToListAsync(cancellationToken);

    /// <summary>Creates or replaces a licence; a new one waits for review and its reminders start again.</summary>
    public Task Save(LicenceRecord l, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO verification.licences (provider_id, service_id, licence_type_id, number, expires_on, media_ids, status, created_at, updated_at)
        VALUES ({l.ProviderId}, {l.ServiceId}, {l.LicenceTypeId}, {l.Number}, {l.ExpiresOn}, {l.MediaIds}, {LicenceStatus.Pending}, {clock.Now}, {clock.Now})
        ON CONFLICT (provider_id, service_id) DO UPDATE SET licence_type_id = excluded.licence_type_id, number = excluded.number,
            expires_on = excluded.expires_on, media_ids = excluded.media_ids, status = excluded.status, rejection_reason = NULL,
            reminded_days = NULL, reminded_on = NULL, updated_at = excluded.updated_at
        """, cancellationToken);

    /// <summary>Approves or rejects a pending licence; reports whether one was pending.</summary>
    public async Task<bool> Decide(Guid providerId, Guid serviceId, bool approve, string? reason, CancellationToken cancellationToken) =>
        await db.Database.ExecuteSqlAsync($"""
            UPDATE verification.licences SET status = {(approve ? LicenceStatus.Approved : LicenceStatus.Rejected)},
                rejection_reason = {reason}, updated_at = {clock.Now}
            WHERE provider_id = {providerId} AND service_id = {serviceId} AND status = {LicenceStatus.Pending}
            """, cancellationToken) > 0;

    /// <summary>
    /// The last valid day of each partner's licence for the service, for those who have one;
    /// null for a licence whose type keeps no end date.
    /// </summary>
    public async Task<Dictionary<Guid, DateOnly?>> ExpiryFor(Guid serviceId, IReadOnlyCollection<Guid> providerIds, CancellationToken cancellationToken) =>
        await db.Set<LicenceRecord>().AsNoTracking()
            .Where(l => l.ServiceId == serviceId && providerIds.Contains(l.ProviderId) && l.Status != LicenceStatus.Rejected)
            .ToDictionaryAsync(l => l.ProviderId, l => l.ExpiresOn, cancellationToken);

    /// <summary>Licences that end by `until`, the ones that may need a reminder.</summary>
    public Task<List<LicenceRecord>> EndingBy(DateOnly until, CancellationToken cancellationToken) =>
        db.Set<LicenceRecord>().AsNoTracking().Where(l => l.ExpiresOn != null && l.ExpiresOn <= until).ToListAsync(cancellationToken);

    /// <summary>Records the reminder sent for a licence.</summary>
    public Task MarkReminded(LicenceRecord l, int days, DateOnly on, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        UPDATE verification.licences SET reminded_days = {days}, reminded_on = {on}
        WHERE provider_id = {l.ProviderId} AND service_id = {l.ServiceId}
        """, cancellationToken);
}
