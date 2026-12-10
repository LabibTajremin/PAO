using PAO.Core.Areas.Verification.Repositories;
using PAO.Core.Areas.Verification.Services;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Verification.Features.Review.Commands;

/// <summary>The reviewer: who decides, with which roles (their sections, ADR-0047).</summary>
public sealed record Reviewer(Guid Id, IReadOnlyList<string> Roles);

/// <summary>
/// approveVerificationItem and rejectVerificationItem: a verifier's decision on one item of
/// their sections. A rejection sends the item back to the merchant with the reason, which is
/// how a verifier asks for changes.
/// </summary>
public sealed record DecideVerificationItem(Guid Merchant, string Item, Reviewer Verifier, bool Approve, string Reason) : ICommand<VerificationReviewView>;

/// <summary>claimNextVerification (A17): the oldest merchant in a section that nobody else holds.</summary>
public sealed record ClaimNextVerification(string Item, Reviewer Verifier) : ICommand<VerificationQueueView>;

/// <summary>Answers <see cref="DecideVerificationItem"/>; the decision ends any claim on the item.</summary>
public sealed class DecideVerificationItemHandler(ReviewItems reviews, ReviewScope scope, ReviewQueueRepository queue)
    : IRequestHandler<DecideVerificationItem, VerificationReviewView>
{
    /// <inheritdoc />
    public async Task<VerificationReviewView> Handle(DecideVerificationItem request, CancellationToken cancellationToken)
    {
        var sections = await scope.Require(request.Verifier.Roles, request.Item, cancellationToken);
        await reviews.Decide(request.Merchant, request.Item, request.Verifier.Id, request.Approve, request.Reason, cancellationToken);
        await queue.Release(request.Merchant, request.Item, cancellationToken);
        return await reviews.Review(request.Merchant, sections, cancellationToken);
    }
}

/// <summary>Answers <see cref="ClaimNextVerification"/> with the claimed row, or none when the section is clear.</summary>
public sealed class ClaimNextVerificationHandler(ReviewItems reviews, ReviewScope scope, ReviewQueueRepository queue, VerificationStates states)
    : IRequestHandler<ClaimNextVerification, VerificationQueueView>
{
    /// <inheritdoc />
    public async Task<VerificationQueueView> Handle(ClaimNextVerification request, CancellationToken cancellationToken)
    {
        var sections = await scope.Require(request.Verifier.Roles, request.Item, cancellationToken);
        var now = states.Now;
        var won = await queue.ClaimNext(request.Item, request.Verifier.Id, now, now + ReviewSections.ClaimFor, cancellationToken);
        if (won is not { } id)
        {
            return new VerificationQueueView { Items = [] };
        }
        var rows = await queue.Queue(new QueueFilter(sections, request.Item, null, [id]), new Page(null, null, 1), cancellationToken);
        return new VerificationQueueView { Items = await reviews.Queue(rows, cancellationToken) };
    }
}
