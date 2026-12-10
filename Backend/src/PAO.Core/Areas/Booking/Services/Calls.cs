using PAO.Core.Areas.Booking.Repositories;
using PAO.EF.Booking;
using PAO.Infrastructure.Calls;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Booking.Services;

/// <summary>
/// Free in-app calls between the two sides of an active booking (C74, M40; ADR-0053). Each
/// call has its own LiveKit room, and only its two parties get a token for it, so phone
/// numbers are never exchanged.
/// </summary>
public sealed class Calls(CallRepository repository, BookingAccess access, LiveKitTokens tokens)
{
    /// <summary>Rings the other side of an active booking the party takes part in on `side`.</summary>
    public async Task<CallSessionView> Start(Guid bookingId, Guid party, Side side, CancellationToken cancellationToken)
    {
        var b = await access.Owned(bookingId, party, side, cancellationToken);
        if (!BookingStates.Active.Contains(b.Status))
        {
            throw new DomainException(BookingReasons.CallNotAllowed);
        }
        var callerSide = side == Side.Customer ? BookingActor.Customer : BookingActor.Provider;
        var call = new CallRecord
        {
            Id = access.NewId(),
            BookingId = b.Id,
            CallerId = party,
            CalleeId = side == Side.Customer ? b.Provider.Id : b.Customer.Id,
            CallerSide = callerSide,
            Status = CallStatus.Ringing,
            StartedAt = access.Now,
        };
        await repository.Add(call, access.Event(new CallStarted { CallId = call.Id, To = Other(callerSide) }, b), cancellationToken);
        return Session(call, party);
    }

    /// <summary>The callee picks up; a retried answer gets a fresh token for the same call.</summary>
    public async Task<CallSessionView> Answer(Guid callId, Guid party, CancellationToken cancellationToken)
    {
        var call = await Mine(callId, party, cancellationToken);
        if (call.CalleeId == party && call.Status == CallStatus.Ringing)
        {
            await repository.Move(call.Id, CallStatus.Ringing, CallStatus.Answered, access.Now, null, cancellationToken);
            call = await Mine(callId, party, cancellationToken);
        }
        if (call.CalleeId != party || call.Status != CallStatus.Answered)
        {
            throw new DomainException(BookingReasons.CallOver);
        }
        return Session(call, party);
    }

    /// <summary>
    /// Hangs up: an unanswered call is missed when the caller gives up and declined when the
    /// callee refuses; an answered one ends. A call already over is returned as it is.
    /// </summary>
    public async Task<CallView> End(Guid callId, Guid party, CancellationToken cancellationToken)
    {
        var call = await Mine(callId, party, cancellationToken);
        if (call.Status == CallStatus.Ringing && call.CallerId == party)
        {
            var b = await access.Queries.Get(call.BookingId, cancellationToken);
            var missed = access.Event(new CallMissed { CallId = call.Id, To = Other(call.CallerSide) }, b);
            await repository.Move(call.Id, CallStatus.Ringing, CallStatus.Missed, access.Now, missed, cancellationToken);
        }
        else if (call.Status == CallStatus.Ringing)
        {
            await repository.Move(call.Id, CallStatus.Ringing, CallStatus.Declined, access.Now, null, cancellationToken);
        }
        else if (call.Status == CallStatus.Answered)
        {
            await repository.Move(call.Id, CallStatus.Answered, CallStatus.Ended, access.Now, null, cancellationToken);
        }
        return View(await Mine(callId, party, cancellationToken));
    }

    /// <summary>The call log of a booking the party takes part in on `side`.</summary>
    public async Task<CallListView> List(Guid bookingId, Guid party, Side side, CancellationToken cancellationToken)
    {
        await access.Owned(bookingId, party, side, cancellationToken);
        return new CallListView { Items = (await repository.List(bookingId, cancellationToken)).ConvertAll(View) };
    }

    private async Task<CallRecord> Mine(Guid callId, Guid party, CancellationToken cancellationToken)
    {
        var call = await repository.Get(callId, cancellationToken);
        return call is not null && (call.CallerId == party || call.CalleeId == party) ? call : throw new DomainException(BookingReasons.NotFound);
    }

    private CallSessionView Session(CallRecord call, Guid party) => new()
    {
        Details = View(call),
        Url = tokens.Url,
        Token = tokens.Issue(party.ToString(), $"call-{call.Id}"),
    };

    private static string Other(string side) => side == BookingActor.Customer ? BookingActor.Provider : BookingActor.Customer;

    private static CallView View(CallRecord c) => new()
    {
        Id = c.Id,
        BookingId = c.BookingId,
        CallerSide = c.CallerSide,
        Status = c.Status,
        StartedAt = c.StartedAt,
        AnsweredAt = c.AnsweredAt,
        EndedAt = c.EndedAt,
    };
}
