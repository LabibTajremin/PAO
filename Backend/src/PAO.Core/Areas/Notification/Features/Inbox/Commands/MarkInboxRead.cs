using PAO.Core.Areas.Notification.Repositories;
using PAO.Infrastructure.Data;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Features.Inbox.Commands;

/// <summary>Marks one of the customer's inbox entries read; `notification.not_found` otherwise.</summary>
public sealed record MarkInboxRead(Guid Recipient, Guid MessageId) : ICommand;

/// <summary>Answers <see cref="MarkInboxRead"/>.</summary>
public sealed class MarkInboxReadHandler(InboxRepository repository, IClock clock) : IRequestHandler<MarkInboxRead, Unit>
{
    /// <inheritdoc />
    public async Task<Unit> Handle(MarkInboxRead request, CancellationToken cancellationToken)
    {
        await repository.MarkRead(request.Recipient, request.MessageId, clock.Now, cancellationToken);
        return Unit.Value;
    }
}
