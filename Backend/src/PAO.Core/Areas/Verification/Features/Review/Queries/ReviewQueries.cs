using System.Globalization;
using PAO.Core.Areas.Verification.Repositories;
using PAO.Core.Areas.Verification.Services;
using PAO.Infrastructure.Http;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Verification.Features.Review.Queries;

/// <summary>What the queue is asked for: one item type or service, or a name or phone (`Text`).</summary>
public sealed record QueueAsk(string? ItemType, Guid? ServiceId, string? Text, string? Cursor, int? Limit);

/// <summary>listVerificationQueue (A-03, A17): the reviewer's sections only, oldest first.</summary>
public sealed record ListVerificationQueue(IReadOnlyList<string> Roles, QueueAsk Ask) : IQuery<VerificationQueueView>;

/// <summary>getVerificationReview (A06), limited to the reviewer's sections.</summary>
public sealed record GetVerificationReview(IReadOnlyList<string> Roles, Guid Merchant) : IQuery<VerificationReviewView>;

/// <summary>Answers <see cref="ListVerificationQueue"/> with a look-ahead row to know whether a next page exists.</summary>
public sealed class ListVerificationQueueHandler(ReviewQueueRepository repository, ReviewItems reviews, ReviewScope scope, VerificationPeers peers)
    : IRequestHandler<ListVerificationQueue, VerificationQueueView>
{
    // Enough matches for any one name; a search is read, not paged through.
    private const int SearchLimit = 200;

    /// <inheritdoc />
    public async Task<VerificationQueueView> Handle(ListVerificationQueue request, CancellationToken cancellationToken)
    {
        var ask = request.Ask;
        var sections = ask.ItemType is { } type
            ? await scope.Require(request.Roles, type, cancellationToken)
            : await scope.Sections(request.Roles, cancellationToken);
        var text = ask.Text?.Trim() ?? string.Empty;
        var found = text.Length == 0 ? null : await peers.Search(text, SearchLimit, cancellationToken);
        var size = Cursor.PageSize(ask.Limit);
        var rows = await repository.Queue(new QueueFilter(sections, ask.ItemType, ask.ServiceId, found), PageOf(ask.Cursor, size), cancellationToken);
        var shown = rows.Take(size).ToList();
        var next = rows.Count > size ? new Cursor(shown[^1].SubmittedAt.ToString("O", CultureInfo.InvariantCulture), shown[^1].ProviderId.ToString()).Encode() : null;
        return new VerificationQueueView { Items = await reviews.Queue(shown, cancellationToken), NextCursor = next };
    }

    /// <summary>A keyset page asking for one look-ahead row; a malformed cursor is a 422.</summary>
    public static Page PageOf(string? text, int size) =>
        Cursor.Decode(text) is { } c
            ? new Page(DateTimeOffset.Parse(c.CreatedAt, CultureInfo.InvariantCulture), Guid.Parse(c.Id), size + 1)
            : new Page(null, null, size + 1);
}

/// <summary>Answers <see cref="GetVerificationReview"/>.</summary>
public sealed class GetVerificationReviewHandler(ReviewItems reviews, ReviewScope scope) : IRequestHandler<GetVerificationReview, VerificationReviewView>
{
    /// <inheritdoc />
    public async Task<VerificationReviewView> Handle(GetVerificationReview request, CancellationToken cancellationToken) =>
        await reviews.Review(request.Merchant, await scope.Sections(request.Roles, cancellationToken), cancellationToken);
}
