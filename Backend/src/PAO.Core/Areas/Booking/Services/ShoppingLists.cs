using System.Text.Json;
using PAO.Core.Areas.Booking.Repositories;
using PAO.EF.Booking;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Areas.Media;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Booking.Services;

/// <summary>The list, budget and receipt of Bazar orders (C71; ADR-0051).</summary>
public sealed class ShoppingLists(ShoppingListRepository repository, BookingAccess access, BookingPeers peers)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    /// <summary>
    /// Checks the list and attaches its photo before the booking exists, so a bad list never
    /// leaves a booking behind; returns the trimmed items.
    /// </summary>
    public async Task<List<ShoppingItem>> Check(Guid customerId, ShoppingListInput list, CancellationToken cancellationToken)
    {
        var items = list.Items.Select(i => new ShoppingItem { Name = i.Name.Trim(), Quantity = i.Quantity.Trim() }).ToList();
        var bad = items.Count is 0 or > 40 || list.BudgetPaisa is < 10_000 or > 5_000_000
            || items.Exists(i => i.Name.Length is 0 or > 60 || i.Quantity.Length is 0 or > 20);
        if (bad)
        {
            throw new DomainException(BookingReasons.Invalid);
        }
        if (list.ListMediaId is { } photo)
        {
            await peers.Attach(customerId, photo, MediaPurpose.BazarList, cancellationToken);
        }
        return items;
    }

    /// <summary>Stores the checked list for the order's booking.</summary>
    public Task Add(Guid bookingId, ShoppingListInput list, List<ShoppingItem> items, CancellationToken cancellationToken) =>
        repository.Add(new ShoppingListRecord
        {
            BookingId = bookingId,
            Items = JsonSerializer.Serialize(items, Json),
            BudgetPaisa = list.BudgetPaisa,
            ListMediaId = list.ListMediaId,
            ReceiptMediaIds = [],
        }, cancellationToken);

    /// <summary>The list of a Bazar order the party takes part in on `side`.</summary>
    public async Task<ShoppingListView> Get(Guid bookingId, Guid party, Side side, CancellationToken cancellationToken)
    {
        await access.Owned(bookingId, party, side, cancellationToken);
        return await View(party, await Stored(bookingId, cancellationToken), cancellationToken);
    }

    /// <summary>
    /// Records the receipt of a Bazar job in progress; the booking total becomes the fee
    /// plus the receipt, saved together with the receipt.
    /// </summary>
    public async Task<ShoppingListView> Receipt(Guid bookingId, Guid providerId, ShoppingReceiptInput input, CancellationToken cancellationToken)
    {
        var photos = input.MediaIds;
        if (input.AmountPaisa < 100 || photos.Count is 0 or > 5 || photos.Distinct().Count() != photos.Count)
        {
            throw new DomainException(BookingReasons.Invalid);
        }
        await access.Owned(bookingId, providerId, Side.Provider, cancellationToken);
        var list = await Stored(bookingId, cancellationToken);
        if (input.AmountPaisa > list.BudgetPaisa)
        {
            throw new DomainException(BookingReasons.Invalid);
        }
        foreach (var photo in photos)
        {
            await peers.Attach(providerId, photo, MediaPurpose.Receipt, cancellationToken);
        }
        await using (var tx = await repository.Begin(cancellationToken))
        {
            await access.AsProvider(bookingId, providerId, b =>
            {
                BookingAccess.Refuse(b.Status == BookingStatus.InProgress ? null : BookingReasons.InvalidTransition);
                b.TotalPaisa = BookingStates.Total(b.Lines) + input.AmountPaisa;
                return null;
            }, cancellationToken);
            await repository.SaveReceipt(bookingId, input.AmountPaisa, [.. photos], cancellationToken);
            await tx.CommitAsync(cancellationToken);
        }
        return await View(providerId, await Stored(bookingId, cancellationToken), cancellationToken);
    }

    /// <summary>
    /// The receipt inside a booking's total; a Bazar job is completed only once it is
    /// recorded (`booking.receipt_missing`).
    /// </summary>
    public static long ReceiptOf(StoredBooking b)
    {
        var receipt = b.TotalPaisa - BookingStates.Total(b.Lines);
        BookingAccess.Refuse(b.ServiceModel == ServiceModel.ShoppingList && receipt == 0 ? BookingReasons.ReceiptMissing : null);
        return receipt;
    }

    private async Task<ShoppingListRecord> Stored(Guid bookingId, CancellationToken cancellationToken) =>
        await repository.Get(bookingId, cancellationToken) ?? throw new DomainException(BookingReasons.NotFound);

    private async Task<ShoppingListView> View(Guid viewer, ShoppingListRecord l, CancellationToken cancellationToken)
    {
        var receipts = new List<string>(l.ReceiptMediaIds.Length);
        foreach (var photo in l.ReceiptMediaIds)
        {
            receipts.AddRange(await peers.PhotoUrl(viewer, photo, cancellationToken) is { } url ? [url] : []);
        }
        return new ShoppingListView
        {
            BookingId = l.BookingId,
            Items = JsonSerializer.Deserialize<List<ShoppingItem>>(l.Items, Json)!,
            BudgetPaisa = l.BudgetPaisa,
            ListPhotoUrl = l.ListMediaId is { } list ? await peers.PhotoUrl(viewer, list, cancellationToken) : null,
            ReceiptPaisa = l.ReceiptPaisa,
            ReceiptPhotoUrls = receipts,
        };
    }
}
