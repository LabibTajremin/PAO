using Microsoft.EntityFrameworkCore;
using PAO.EF;

namespace PAO.Core.Areas.Verification.Repositories;

/// <summary>A submitted merchant with items waiting for a decision (A-03).</summary>
public sealed record QueueRow
{
    /// <summary>The merchant.</summary>
    public Guid ProviderId { get; init; }
    /// <summary>When the enrolment was submitted.</summary>
    public DateTimeOffset SubmittedAt { get; init; }
    /// <summary>The services offered.</summary>
    public Guid[] ServiceIds { get; init; } = [];
    /// <summary>Items waiting, by type.</summary>
    public string[] PendingItems { get; init; } = [];
}

/// <summary>
/// What the queue shows: pending items of `Sections` only, optionally one item type, one
/// service, or the merchants a search found (`Providers`, when not null).
/// </summary>
public sealed record QueueFilter(IReadOnlyList<string> Sections, string? ItemType, Guid? ServiceId, IReadOnlyList<Guid>? Providers);

/// <summary>One section's waiting work (A17).</summary>
public sealed record SectionRow
{
    /// <summary>The item type.</summary>
    public string ItemType { get; init; } = string.Empty;
    /// <summary>Merchants waiting.</summary>
    public int Pending { get; init; }
    /// <summary>Merchants waiting that no other reviewer holds.</summary>
    public int Unclaimed { get; init; }
    /// <summary>The oldest submission waiting.</summary>
    public DateTimeOffset Oldest { get; init; }
}

/// <summary>The review queue by section and the claims of "Claim next" (ADR-0047).</summary>
public sealed class ReviewQueueRepository(PaoDbContext db)
{
    /// <summary>Submitted merchants with pending items, oldest first.</summary>
    public Task<List<QueueRow>> Queue(QueueFilter filter, Page page, CancellationToken cancellationToken)
    {
        var sections = filter.Sections.ToArray();
        var anyone = filter.Providers is null;
        var ids = filter.Providers?.ToArray() ?? [];
        return db.Database.SqlQuery<QueueRow>($"""
            SELECT l.provider_id AS "ProviderId", l.submitted_at AS "SubmittedAt", l.service_ids AS "ServiceIds",
                array_agg(i.item_type ORDER BY i.item_type)::text[] AS "PendingItems"
            FROM verification.levels l
            JOIN verification.items i ON i.provider_id = l.provider_id AND i.status = 'pending' AND i.item_type = ANY({sections})
            WHERE l.submitted_at IS NOT NULL
              AND ({anyone} OR l.provider_id = ANY({ids}))
              AND ({filter.ServiceId}::uuid IS NULL OR {filter.ServiceId}::uuid = ANY(l.service_ids))
              AND ({page.At}::timestamptz IS NULL OR (l.submitted_at, l.provider_id) > ({page.At}::timestamptz, {page.Id}::uuid))
            GROUP BY l.provider_id, l.submitted_at, l.service_ids
            HAVING {filter.ItemType}::text IS NULL OR {filter.ItemType}::text = ANY(array_agg(i.item_type))
            ORDER BY l.submitted_at, l.provider_id LIMIT {page.Limit}
            """).ToListAsync(cancellationToken);
    }

    /// <summary>The waiting work of each of `sections` that has any; claims of `admin` count as free.</summary>
    public Task<List<SectionRow>> Sections(IReadOnlyList<string> sections, Guid admin, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var types = sections.ToArray();
        return db.Database.SqlQuery<SectionRow>($"""
            SELECT i.item_type AS "ItemType", count(*)::int AS "Pending",
                count(*) FILTER (WHERE c.provider_id IS NULL OR c.expires_at <= {now} OR c.admin_id = {admin})::int AS "Unclaimed",
                min(l.submitted_at) AS "Oldest"
            FROM verification.levels l
            JOIN verification.items i ON i.provider_id = l.provider_id AND i.status = 'pending'
            LEFT JOIN verification.claims c ON c.provider_id = i.provider_id AND c.item_type = i.item_type
            WHERE l.submitted_at IS NOT NULL AND i.item_type = ANY({types})
            GROUP BY i.item_type
            """).ToListAsync(cancellationToken);
    }

    /// <summary>
    /// Gives `admin` the oldest merchant waiting in `itemType` that nobody else holds, until
    /// `until`; null when there is none. The conditional upsert lets only one of two racing
    /// reviewers win an expired or fresh claim.
    /// </summary>
    public async Task<Guid?> ClaimNext(string itemType, Guid admin, DateTimeOffset now, DateTimeOffset until, CancellationToken cancellationToken)
    {
        var won = await db.Database.SqlQuery<Guid>($"""
            INSERT INTO verification.claims AS held (provider_id, item_type, admin_id, expires_at)
            SELECT i.provider_id, i.item_type, {admin}, {until}
            FROM verification.levels l
            JOIN verification.items i ON i.provider_id = l.provider_id AND i.status = 'pending' AND i.item_type = {itemType}
            LEFT JOIN verification.claims c ON c.provider_id = i.provider_id AND c.item_type = i.item_type
            WHERE l.submitted_at IS NOT NULL AND (c.provider_id IS NULL OR c.expires_at <= {now} OR c.admin_id = {admin})
            ORDER BY l.submitted_at, l.provider_id
            LIMIT 1
            ON CONFLICT (provider_id, item_type) DO UPDATE SET admin_id = EXCLUDED.admin_id, expires_at = EXCLUDED.expires_at
            WHERE held.expires_at <= {now} OR held.admin_id = {admin}
            RETURNING held.provider_id AS "Value"
            """).ToListAsync(cancellationToken);
        return won.Count == 0 ? null : won[0];
    }

    /// <summary>Ends the claim on a decided item.</summary>
    public Task Release(Guid providerId, string itemType, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        DELETE FROM verification.claims WHERE provider_id = {providerId} AND item_type = {itemType}
        """, cancellationToken);
}
