using Microsoft.EntityFrameworkCore;
using PAO.Core.Areas.Billing.Services;
using PAO.EF;
using PAO.EF.Billing;
using PAO.Lib.Areas.Billing;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Billing.Repositories;

/// <summary>Who and what the admin payment list is narrowed to; null means any.</summary>
public sealed record PaymentFilter(IReadOnlyList<Guid>? ProviderIds, int? Year, Guid? ServiceId, string? Status);

/// <summary>A service's section of the payment list: its parts, their total and how many wait.</summary>
public sealed record SectionRow(Guid ServiceId, int Payments, long AmountPaisa, int Pending);

/// <summary>The per-service parts of payments (`billing.payment_parts`) and the queries over them.</summary>
public sealed class PaymentPartsRepository(PaoDbContext db)
{
    /// <summary>The merchant's commissions, oldest first, as a payment settles them.</summary>
    public Task<List<OwedCommission>> Commissions(Guid providerId, CancellationToken cancellationToken) =>
        db.Database.SqlQuery<OwedCommission>($"""
            SELECT service_id AS "ServiceId", amount_paisa AS "AmountPaisa" FROM billing.ledger_entries
            WHERE provider_id = {providerId} AND kind = 'commission' AND amount_paisa > 0
            ORDER BY created_at, id
            """).ToListAsync(cancellationToken);

    /// <summary>What the merchant's earlier payments put toward commissions: all but the rejected.</summary>
    public Task<long> Covered(Guid providerId, CancellationToken cancellationToken) =>
        db.Database.SqlQuery<long>($"""
            SELECT COALESCE(SUM(amount_paisa), 0)::bigint AS "Value" FROM billing.payment_submissions
            WHERE provider_id = {providerId} AND status <> 'rejected'
            """).SingleAsync(cancellationToken);

    /// <summary>The parts of `submissionIds`.</summary>
    public Task<List<PaymentPartRecord>> Parts(IReadOnlyCollection<Guid> submissionIds, CancellationToken cancellationToken) =>
        db.Set<PaymentPartRecord>().AsNoTracking().Where(p => submissionIds.Contains(p.SubmissionId)).ToListAsync(cancellationToken);

    /// <summary>
    /// Confirms one pending part and reports how many of the payment's parts still wait; an
    /// unknown part is `billing.not_found`, a reviewed one `billing.not_pending`.
    /// </summary>
    public async Task<int> ConfirmPart(Guid submissionId, Guid serviceId, Guid reviewerId, DateTimeOffset at, CancellationToken cancellationToken)
    {
        var changed = await db.Database.ExecuteSqlAsync($"""
            UPDATE billing.payment_parts SET status = {BillingKinds.Confirmed}, reviewer_id = {reviewerId}, reviewed_at = {at.ToUniversalTime()}
            WHERE submission_id = {submissionId} AND service_id = {serviceId} AND status = 'pending'
            """, cancellationToken);
        if (changed == 0)
        {
            var exists = await db.Set<PaymentPartRecord>().AnyAsync(p => p.SubmissionId == submissionId && p.ServiceId == serviceId, cancellationToken);
            throw new DomainException(exists ? BillingErrors.NotPending : BillingErrors.NotFound);
        }
        return await db.Set<PaymentPartRecord>().CountAsync(p => p.SubmissionId == submissionId && p.Status == BillingKinds.Pending, cancellationToken);
    }

    /// <summary>Gives every part still pending the payment's review, so a whole-payment decision covers them.</summary>
    public Task Settle(Guid submissionId, string status, Guid reviewerId, DateTimeOffset at, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlAsync($"""
            UPDATE billing.payment_parts SET status = {status}, reviewer_id = {reviewerId}, reviewed_at = {at.ToUniversalTime()}
            WHERE submission_id = {submissionId} AND status = 'pending'
            """, cancellationToken);

    /// <summary>
    /// Payments matching `f`, newest first, strictly before (at, id). With a service the status
    /// is that part's, since a section confirms its own share.
    /// </summary>
    public Task<List<PaymentSubmissionRecord>> Search(PaymentFilter f, DateTimeOffset? beforeAt, Guid? beforeId, int limit, CancellationToken cancellationToken)
    {
        var ids = f.ProviderIds?.ToArray();
        return db.Set<PaymentSubmissionRecord>().FromSql($"""
            SELECT s.* FROM billing.payment_submissions s
            WHERE ({ids}::uuid[] IS NULL OR s.provider_id = ANY({ids}::uuid[]))
              AND ({f.Year}::int IS NULL OR EXTRACT(YEAR FROM s.created_at AT TIME ZONE 'Asia/Dhaka') = {f.Year}::int)
              AND ({f.ServiceId}::uuid IS NOT NULL OR {f.Status}::text IS NULL OR s.status = {f.Status}::text)
              AND ({f.ServiceId}::uuid IS NULL OR EXISTS (
                    SELECT 1 FROM billing.payment_parts p WHERE p.submission_id = s.id AND p.service_id = {f.ServiceId}::uuid
                      AND ({f.Status}::text IS NULL OR p.status = {f.Status}::text)))
              AND ({beforeAt}::timestamptz IS NULL OR (s.created_at, s.id) < ({beforeAt}::timestamptz, {beforeId ?? Guid.Empty}))
            ORDER BY s.created_at DESC, s.id DESC LIMIT {limit}
            """).AsNoTracking().ToListAsync(cancellationToken);
    }

    /// <summary>One row per service with parts among the payments of `f`'s merchants and year.</summary>
    public Task<List<SectionRow>> Sections(PaymentFilter f, CancellationToken cancellationToken)
    {
        var ids = f.ProviderIds?.ToArray();
        return db.Database.SqlQuery<SectionRow>($"""
            SELECT p.service_id AS "ServiceId", COUNT(*)::int AS "Payments",
                   COALESCE(SUM(p.amount_paisa) FILTER (WHERE p.status <> 'rejected'), 0)::bigint AS "AmountPaisa",
                   COUNT(*) FILTER (WHERE p.status = 'pending')::int AS "Pending"
            FROM billing.payment_parts p JOIN billing.payment_submissions s ON s.id = p.submission_id
            WHERE ({ids}::uuid[] IS NULL OR s.provider_id = ANY({ids}::uuid[]))
              AND ({f.Year}::int IS NULL OR EXTRACT(YEAR FROM s.created_at AT TIME ZONE 'Asia/Dhaka') = {f.Year}::int)
            GROUP BY p.service_id
            """).ToListAsync(cancellationToken);
    }
}
