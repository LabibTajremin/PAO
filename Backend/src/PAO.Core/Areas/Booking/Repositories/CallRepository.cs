using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Booking;
using PAO.Infrastructure.Outbox;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Events;

namespace PAO.Core.Areas.Booking.Repositories;

/// <summary>
/// Reads and writes `booking.calls` (ADR-0053). A call and the event that rings or reports it
/// are committed together, joining the command's transaction when there is one, so the push
/// follows exactly the calls that exist.
/// </summary>
public sealed class CallRepository(PaoDbContext db, OutboxWriter outbox)
{
    /// <summary>Stores a new ringing call with the event that rings the other side.</summary>
    public async Task Add(CallRecord call, IDomainEvent ring, CancellationToken cancellationToken)
    {
        await using var own = db.Database.CurrentTransaction is null ? await db.Database.BeginTransactionAsync(cancellationToken) : null;
        db.Add(call);
        await db.SaveChangesAsync(cancellationToken);
        db.Entry(call).State = EntityState.Detached;
        await outbox.Write(db, Schemas.Booking, call.BookingId.ToString(), ring, cancellationToken);
        if (own is not null)
        {
            await own.CommitAsync(cancellationToken);
        }
    }

    /// <summary>A call, if it exists.</summary>
    public Task<CallRecord?> Get(Guid id, CancellationToken cancellationToken) =>
        db.Set<CallRecord>().AsNoTracking().FirstOrDefaultAsync(c => c.Id == id, cancellationToken);

    /// <summary>The latest calls of a booking, newest first.</summary>
    public Task<List<CallRecord>> List(Guid bookingId, CancellationToken cancellationToken) =>
        db.Set<CallRecord>().AsNoTracking().Where(c => c.BookingId == bookingId)
            .OrderByDescending(c => c.StartedAt).ThenByDescending(c => c.Id).Take(50).ToListAsync(cancellationToken);

    /// <summary>
    /// Moves a call from `from` to `to` at `at`, with `report` in the same commit; false when
    /// another request moved it first, so two hang-ups never both count.
    /// </summary>
    public async Task<bool> Move(Guid id, string from, string to, DateTimeOffset at, IDomainEvent? report, CancellationToken cancellationToken)
    {
        await using var own = db.Database.CurrentTransaction is null ? await db.Database.BeginTransactionAsync(cancellationToken) : null;
        var answered = to == CallStatus.Answered;
        var moved = await db.Database.ExecuteSqlAsync($"""
            UPDATE booking.calls
            SET status = {to},
                answered_at = CASE WHEN {answered} THEN {at} ELSE answered_at END,
                ended_at = CASE WHEN {answered} THEN ended_at ELSE {at} END
            WHERE id = {id} AND status = {from}
            """, cancellationToken);
        if (moved == 1 && report is not null)
        {
            await outbox.Write(db, Schemas.Booking, id.ToString(), report, cancellationToken);
        }
        if (own is not null)
        {
            await own.CommitAsync(cancellationToken);
        }
        return moved == 1;
    }
}
