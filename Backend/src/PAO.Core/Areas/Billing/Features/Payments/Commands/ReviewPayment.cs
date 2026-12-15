using FluentValidation;
using PAO.Core.Areas.Billing.Repositories;
using PAO.Core.Areas.Billing.Services;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Billing;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Billing.Features.Payments.Commands;

/// <summary>An admin confirms a payment: the ledger is credited, which can lift the block (ADR-0035 §4).</summary>
public sealed record ConfirmPayment(Guid ActorId, Guid SubmissionId) : ICommand<PaymentSubmissionView>;

/// <summary>
/// An admin confirms one service's part of a payment in that service's section; the payment
/// is confirmed, as by <see cref="ConfirmPayment"/>, once no part waits (owner, 2026-12-15).
/// </summary>
public sealed record ConfirmPaymentPart(Guid ActorId, Guid SubmissionId, Guid ServiceId) : ICommand<PaymentSubmissionView>;

/// <summary>An admin rejects a payment; a reason is required (ADR-0035 §4).</summary>
public sealed record RejectPayment(Guid ActorId, Guid SubmissionId, RejectInput Input) : ICommand<PaymentSubmissionView>;

/// <summary>Checks <see cref="ConfirmPayment"/>.</summary>
public sealed class ConfirmPaymentValidator : AbstractValidator<ConfirmPayment>
{
    /// <summary>A submission.</summary>
    public ConfirmPaymentValidator() => RuleFor(r => r.SubmissionId).NotEmpty();
}

/// <summary>Checks <see cref="ConfirmPaymentPart"/>.</summary>
public sealed class ConfirmPaymentPartValidator : AbstractValidator<ConfirmPaymentPart>
{
    /// <summary>A submission; the service may be the nil id of the part that settles no commission.</summary>
    public ConfirmPaymentPartValidator() => RuleFor(r => r.SubmissionId).NotEmpty();
}

/// <summary>Checks <see cref="RejectPayment"/>.</summary>
public sealed class RejectPaymentValidator : AbstractValidator<RejectPayment>
{
    /// <summary>A reason of 3 to 500 characters once trimmed.</summary>
    public RejectPaymentValidator() => RuleFor(r => r.Input.Reason).Must(s => s.Trim().Length is >= 3 and <= 500);
}

/// <summary>
/// Answers <see cref="ConfirmPayment"/>; every part still waiting is confirmed with it, and
/// `billing.PaymentConfirmed` notifies the merchant and is audited.
/// </summary>
public sealed class ConfirmPaymentHandler(PaymentReview review) : IRequestHandler<ConfirmPayment, PaymentSubmissionView>
{
    /// <inheritdoc />
    public Task<PaymentSubmissionView> Handle(ConfirmPayment request, CancellationToken cancellationToken) =>
        review.Confirm(request.SubmissionId, request.ActorId, cancellationToken);
}

/// <summary>Answers <see cref="ConfirmPaymentPart"/>.</summary>
public sealed class ConfirmPaymentPartHandler(PaymentPartsRepository parts, PaymentReview review, IClock clock)
    : IRequestHandler<ConfirmPaymentPart, PaymentSubmissionView>
{
    /// <inheritdoc />
    public async Task<PaymentSubmissionView> Handle(ConfirmPaymentPart request, CancellationToken cancellationToken)
    {
        var waiting = await parts.ConfirmPart(request.SubmissionId, request.ServiceId, request.ActorId, clock.Now, cancellationToken);
        return waiting == 0
            ? await review.Confirm(request.SubmissionId, request.ActorId, cancellationToken)
            : await review.Current(request.SubmissionId, cancellationToken);
    }
}

/// <summary>
/// Answers <see cref="RejectPayment"/>; the parts still waiting are rejected with it, as the
/// merchant sent one amount. `billing.PaymentRejected` carries the reason to the merchant and
/// the audit log.
/// </summary>
public sealed class RejectPaymentHandler(PaymentReview review) : IRequestHandler<RejectPayment, PaymentSubmissionView>
{
    /// <inheritdoc />
    public Task<PaymentSubmissionView> Handle(RejectPayment request, CancellationToken cancellationToken) =>
        review.Reject(request.SubmissionId, request.ActorId, request.Input.Reason.Trim(), cancellationToken);
}
