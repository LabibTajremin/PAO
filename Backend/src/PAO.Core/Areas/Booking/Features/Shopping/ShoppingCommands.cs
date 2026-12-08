using PAO.Core.Areas.Booking.Features.Requests.Commands;
using PAO.Core.Areas.Booking.Services;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Booking.Features.Shopping;

/// <summary>A Bazar order: the booking with the shopper fee, then its list (C71; ADR-0051).</summary>
public sealed record CreateBazarOrder(Guid CustomerId, string IdempotencyKey, BazarOrderInput Input) : IRequest<BookingView>;

/// <summary>The list of a Bazar order, for the customer or the shopper.</summary>
public sealed record GetShoppingList(Guid BookingId, Guid Party, Side Side) : IQuery<ShoppingListView>;

/// <summary>The shopper records the receipt of a Bazar job in progress.</summary>
public sealed record SaveShoppingReceipt(Guid BookingId, Guid ProviderId, ShoppingReceiptInput Input) : ICommand<ShoppingListView>;

/// <summary>
/// Answers <see cref="CreateBazarOrder"/>. The list is checked, then the booking created; a
/// retry with the same key returns the booking and stores a list the first try could not.
/// </summary>
public sealed class CreateBazarOrderHandler(IMediator mediator, ShoppingLists lists) : IRequestHandler<CreateBazarOrder, BookingView>
{
    /// <inheritdoc />
    public async Task<BookingView> Handle(CreateBazarOrder request, CancellationToken cancellationToken)
    {
        var list = request.Input.List;
        var items = await lists.Check(request.CustomerId, list, cancellationToken);
        var booking = await mediator.Send(new CreateBooking(request.CustomerId, request.IdempotencyKey, request.Input.Booking, true), cancellationToken);
        await lists.Add(booking.Id, list, items, cancellationToken);
        return booking;
    }
}

/// <summary>Answers <see cref="GetShoppingList"/>.</summary>
public sealed class GetShoppingListHandler(ShoppingLists lists) : IRequestHandler<GetShoppingList, ShoppingListView>
{
    /// <inheritdoc />
    public Task<ShoppingListView> Handle(GetShoppingList request, CancellationToken cancellationToken) =>
        lists.Get(request.BookingId, request.Party, request.Side, cancellationToken);
}

/// <summary>Answers <see cref="SaveShoppingReceipt"/>.</summary>
public sealed class SaveShoppingReceiptHandler(ShoppingLists lists) : IRequestHandler<SaveShoppingReceipt, ShoppingListView>
{
    /// <inheritdoc />
    public Task<ShoppingListView> Handle(SaveShoppingReceipt request, CancellationToken cancellationToken) =>
        lists.Receipt(request.BookingId, request.ProviderId, request.Input, cancellationToken);
}
