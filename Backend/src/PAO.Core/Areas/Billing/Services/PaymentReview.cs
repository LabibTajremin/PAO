using PAO.Core.Areas.Billing.Repositories;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Billing;

namespace PAO.Core.Areas.Billing.Services;

/// <summary>
/// The admin's decisions on a whole payment (ADR-0035 §4): the submission, its parts, the
/// ledger and the merchant's event change together.
/// </summary>
public sealed class PaymentReview(
    BillingRepository repository, PaymentPartsRepository parts, BillingAccounts accounts, PaymentDetails details, IClock clock, IIdGenerator ids)
{
    /// <summary>Confirms the payment and every part still waiting; the ledger is credited, which can lift the block.</summary>
    public async Task<PaymentSubmissionView> Confirm(Guid submissionId, Guid actorId, CancellationToken cancellationToken)
    {
        var now = clock.Now;
        var s = await repository.Review(submissionId, BillingKinds.Confirmed, actorId, string.Empty, now, cancellationToken);
        await parts.Settle(s.Id, BillingKinds.Confirmed, actorId, now, cancellationToken);
        await repository.AddCredit(s, ids.NewId(), now, cancellationToken);
        var due = await accounts.Due(s.ProviderId, cancellationToken);
        await repository.Publish(s.ProviderId, PaymentSteps.Event(new PaymentConfirmed(), s, due, actorId), cancellationToken);
        return await details.View(s, cancellationToken);
    }

    /// <summary>Rejects the payment and every part still waiting, with `reason`.</summary>
    public async Task<PaymentSubmissionView> Reject(Guid submissionId, Guid actorId, string reason, CancellationToken cancellationToken)
    {
        var now = clock.Now;
        var s = await repository.Review(submissionId, BillingKinds.Rejected, actorId, reason, now, cancellationToken);
        await parts.Settle(s.Id, BillingKinds.Rejected, actorId, now, cancellationToken);
        var due = await accounts.Due(s.ProviderId, cancellationToken);
        await repository.Publish(s.ProviderId, PaymentSteps.Event(new PaymentRejected(), s, due, actorId), cancellationToken);
        return await details.View(s, cancellationToken);
    }

    /// <summary>The payment as it stands.</summary>
    public async Task<PaymentSubmissionView> Current(Guid submissionId, CancellationToken cancellationToken) =>
        await details.View(await repository.Submission(submissionId, cancellationToken), cancellationToken);
}
