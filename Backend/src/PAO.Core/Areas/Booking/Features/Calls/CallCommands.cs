using PAO.Core.Areas.Booking.Services;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Booking.Features.Calls;

/// <summary>Rings the other side of an active booking (ADR-0053).</summary>
public sealed record StartCall(Guid BookingId, Guid Party, Side Side) : ICommand<CallSessionView>;

/// <summary>The callee picks up.</summary>
public sealed record AnswerCall(Guid CallId, Guid Party) : ICommand<CallSessionView>;

/// <summary>Either side hangs up or refuses.</summary>
public sealed record EndCall(Guid CallId, Guid Party) : ICommand<CallView>;

/// <summary>A booking's call log.</summary>
public sealed record ListCalls(Guid BookingId, Guid Party, Side Side) : IQuery<CallListView>;

/// <summary>Answers <see cref="StartCall"/>.</summary>
public sealed class StartCallHandler(Services.Calls calls) : IRequestHandler<StartCall, CallSessionView>
{
    /// <inheritdoc />
    public Task<CallSessionView> Handle(StartCall request, CancellationToken cancellationToken) =>
        calls.Start(request.BookingId, request.Party, request.Side, cancellationToken);
}

/// <summary>Answers <see cref="AnswerCall"/>.</summary>
public sealed class AnswerCallHandler(Services.Calls calls) : IRequestHandler<AnswerCall, CallSessionView>
{
    /// <inheritdoc />
    public Task<CallSessionView> Handle(AnswerCall request, CancellationToken cancellationToken) =>
        calls.Answer(request.CallId, request.Party, cancellationToken);
}

/// <summary>Answers <see cref="EndCall"/>.</summary>
public sealed class EndCallHandler(Services.Calls calls) : IRequestHandler<EndCall, CallView>
{
    /// <inheritdoc />
    public Task<CallView> Handle(EndCall request, CancellationToken cancellationToken) =>
        calls.End(request.CallId, request.Party, cancellationToken);
}

/// <summary>Answers <see cref="ListCalls"/>.</summary>
public sealed class ListCallsHandler(Services.Calls calls) : IRequestHandler<ListCalls, CallListView>
{
    /// <inheritdoc />
    public Task<CallListView> Handle(ListCalls request, CancellationToken cancellationToken) =>
        calls.List(request.BookingId, request.Party, request.Side, cancellationToken);
}
