using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using PAO.EF;
using PAO.EF.Booking;
using PAO.Infrastructure.Data;

namespace PAO.Core.Areas.Booking.Repositories;

/// <summary>Reads and writes `booking.shopping_lists` (ADR-0051).</summary>
public sealed class ShoppingListRepository(PaoDbContext db, IClock clock)
{
    /// <summary>Stores the list of a new Bazar order; a retried order keeps the first list.</summary>
    public Task Add(ShoppingListRecord l, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO booking.shopping_lists (booking_id, items, budget_paisa, list_media_id, created_at, updated_at)
        VALUES ({l.BookingId}, {l.Items}::jsonb, {l.BudgetPaisa}, {l.ListMediaId}, {clock.Now}, {clock.Now})
        ON CONFLICT (booking_id) DO NOTHING
        """, cancellationToken);

    /// <summary>The list of a booking, if it is a Bazar order.</summary>
    public Task<ShoppingListRecord?> Get(Guid bookingId, CancellationToken cancellationToken) =>
        db.Set<ShoppingListRecord>().AsNoTracking().FirstOrDefaultAsync(l => l.BookingId == bookingId, cancellationToken);

    /// <summary>Records or replaces the receipt.</summary>
    public Task SaveReceipt(Guid bookingId, long amountPaisa, Guid[] mediaIds, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        UPDATE booking.shopping_lists SET receipt_paisa = {amountPaisa}, receipt_media_ids = {mediaIds}, updated_at = {clock.Now}
        WHERE booking_id = {bookingId}
        """, cancellationToken);

    /// <summary>A transaction the receipt and the booking total are saved in together.</summary>
    public Task<IDbContextTransaction> Begin(CancellationToken cancellationToken) => db.Database.BeginTransactionAsync(cancellationToken);
}
