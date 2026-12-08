using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Merchant;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Merchant;

namespace PAO.Core.Areas.Merchant.Repositories;

/// <summary>Reads and writes caterer setups and menu photos (ADR-0051).</summary>
public sealed class CateringRepository(PaoDbContext db, IClock clock)
{
    /// <summary>The setups of `providerIds` that have one.</summary>
    public Task<List<CatererProfileRecord>> Profiles(IReadOnlyCollection<Guid> providerIds, CancellationToken cancellationToken) =>
        db.Set<CatererProfileRecord>().AsNoTracking().Where(c => providerIds.Contains(c.ProviderId)).ToListAsync(cancellationToken);

    /// <summary>Creates or replaces a setup.</summary>
    public Task SaveProfile(CatererProfileRecord c, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO provider.caterer_profiles (provider_id, office, party, days, radius_km, min_boxes, min_guests, updated_at)
        VALUES ({c.ProviderId}, {c.Office}, {c.Party}, {c.Days}, {c.RadiusKm}, {c.MinBoxes}, {c.MinGuests}, {clock.Now})
        ON CONFLICT (provider_id) DO UPDATE SET office = excluded.office, party = excluded.party, days = excluded.days,
            radius_km = excluded.radius_km, min_boxes = excluded.min_boxes, min_guests = excluded.min_guests, updated_at = excluded.updated_at
        """, cancellationToken);

    /// <summary>The caterers' photos, oldest first; `status` narrows them.</summary>
    public Task<List<MenuPhotoRecord>> Photos(IReadOnlyCollection<Guid> providerIds, string? status, CancellationToken cancellationToken) =>
        db.Set<MenuPhotoRecord>().AsNoTracking()
            .Where(p => providerIds.Contains(p.ProviderId) && (status == null || p.Status == status))
            .OrderBy(p => p.CreatedAt).ThenBy(p => p.Id).ToListAsync(cancellationToken);

    /// <summary>Photos in one review state across caterers, oldest first, at most 100.</summary>
    public Task<List<MenuPhotoRecord>> InState(string status, CancellationToken cancellationToken) =>
        db.Set<MenuPhotoRecord>().AsNoTracking().Where(p => p.Status == status)
            .OrderBy(p => p.CreatedAt).ThenBy(p => p.Id).Take(100).ToListAsync(cancellationToken);

    /// <summary>One photo, if it exists.</summary>
    public Task<MenuPhotoRecord?> Photo(Guid id, CancellationToken cancellationToken) =>
        db.Set<MenuPhotoRecord>().AsNoTracking().FirstOrDefaultAsync(p => p.Id == id, cancellationToken);

    /// <summary>Adds a photo waiting for review.</summary>
    public Task AddPhoto(MenuPhotoRecord p, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO provider.menu_photos (id, provider_id, media_id, status, created_at)
        VALUES ({p.Id}, {p.ProviderId}, {p.MediaId}, {MenuPhotoStatus.Pending}, {p.CreatedAt})
        ON CONFLICT (media_id) DO NOTHING
        """, cancellationToken);

    /// <summary>Removes a photo.</summary>
    public Task RemovePhoto(Guid id, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlAsync($"DELETE FROM provider.menu_photos WHERE id = {id}", cancellationToken);

    /// <summary>Approves or rejects a pending photo; reports whether one was pending.</summary>
    public async Task<bool> Decide(Guid id, bool approve, string? reason, CancellationToken cancellationToken) =>
        await db.Database.ExecuteSqlAsync($"""
            UPDATE provider.menu_photos SET status = {(approve ? MenuPhotoStatus.Approved : MenuPhotoStatus.Rejected)},
                rejection_reason = {reason}, decided_at = {clock.Now}
            WHERE id = {id} AND status = {MenuPhotoStatus.Pending}
            """, cancellationToken) > 0;
}
