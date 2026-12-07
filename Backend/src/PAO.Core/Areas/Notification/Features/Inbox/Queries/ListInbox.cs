using System.Globalization;
using FluentValidation;
using PAO.Core.Areas.Notification.Repositories;
using PAO.EF.Notification;
using PAO.Infrastructure.Http;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Features.Inbox.Queries;

/// <summary>One page of the customer's inbox (C75), all or one kind, with the unread count.</summary>
public sealed record ListInbox(Guid Recipient, string? Kind, string? Cursor, int? Limit) : IQuery<InboxListView>;

/// <summary>Checks <see cref="ListInbox"/>.</summary>
public sealed class ListInboxValidator : AbstractValidator<ListInbox>
{
    /// <summary>The kind, when given, is `offer` or `message`.</summary>
    public ListInboxValidator() => RuleFor(r => r.Kind).Must(k => k is null || InboxKind.IsKind(k));
}

/// <summary>Answers <see cref="ListInbox"/> with a look-ahead row to know whether a next page exists.</summary>
public sealed class ListInboxHandler(InboxRepository repository) : IRequestHandler<ListInbox, InboxListView>
{
    /// <inheritdoc />
    public async Task<InboxListView> Handle(ListInbox request, CancellationToken cancellationToken)
    {
        var cursor = Cursor.Decode(request.Cursor);
        var size = Cursor.PageSize(request.Limit);
        (DateTimeOffset, Guid)? before = cursor is null
            ? null
            : (DateTimeOffset.Parse(cursor.CreatedAt, CultureInfo.InvariantCulture), Guid.Parse(cursor.Id));
        var rows = await repository.List(request.Recipient, request.Kind, before, size + 1, cancellationToken);
        var items = rows.Take(size).ToList();
        var next = rows.Count > size ? new Cursor(items[^1].CreatedAt.ToString("O", CultureInfo.InvariantCulture), items[^1].Id.ToString()).Encode() : null;
        return new InboxListView
        {
            Items = [.. items.Select(View)],
            UnreadCount = await repository.Unread(request.Recipient, cancellationToken),
            NextCursor = next,
        };
    }

    private static InboxMessageView View(InboxMessageRecord m) => new()
    {
        Id = m.Id,
        Kind = m.Kind,
        Title = m.Title,
        Body = m.Body,
        Code = m.Code,
        DiscountPercent = m.DiscountPercent,
        DiscountCapPaisa = m.DiscountCapPaisa,
        ExpiresAt = m.ExpiresAt,
        Read = m.ReadAt is not null,
        CreatedAt = m.CreatedAt,
    };
}
