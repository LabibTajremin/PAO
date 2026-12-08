using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Booking.Features.Calls;
using PAO.Core.Areas.Booking.Services;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Booking.Controllers;

/// <summary>A customer's free calls with the provider of a booking (C74; ADR-0053).</summary>
[ApiController]
[Area("Booking")]
[Route("v1/customer")]
[ErrorMap(typeof(BookingErrorMap))]
[Customer(Permission = "booking:read:own")]
public sealed class CustomerCallsController(IMediator mediator) : ControllerBase
{
    /// <summary>startBookingCall.</summary>
    [HttpPost("bookings/{bookingId}/calls")]
    public async Task<IActionResult> Start(Guid bookingId) =>
        StatusCode(201, await mediator.Send(new StartCall(bookingId, HttpContext.Caller().AccountId, Side.Customer), HttpContext.RequestAborted));

    /// <summary>listBookingCalls.</summary>
    [HttpGet("bookings/{bookingId}/calls")]
    public Task<CallListView> List(Guid bookingId) =>
        mediator.Send(new ListCalls(bookingId, HttpContext.Caller().AccountId, Side.Customer), HttpContext.RequestAborted);

    /// <summary>answerCustomerCall.</summary>
    [HttpPost("calls/{callId}/answer")]
    public Task<CallSessionView> Answer(Guid callId) =>
        mediator.Send(new AnswerCall(callId, HttpContext.Caller().AccountId), HttpContext.RequestAborted);

    /// <summary>endCustomerCall.</summary>
    [HttpPost("calls/{callId}/end")]
    public Task<CallView> End(Guid callId) =>
        mediator.Send(new EndCall(callId, HttpContext.Caller().AccountId), HttpContext.RequestAborted);
}

/// <summary>A provider's free calls with the customer of a job (M40; ADR-0053).</summary>
[ApiController]
[Area("Booking")]
[Route("v1/provider")]
[ErrorMap(typeof(BookingErrorMap))]
[Merchant(Permission = "job:read:own")]
public sealed class ProviderCallsController(IMediator mediator) : ControllerBase
{
    /// <summary>startJobCall.</summary>
    [HttpPost("jobs/{bookingId}/calls")]
    public async Task<IActionResult> Start(Guid bookingId) =>
        StatusCode(201, await mediator.Send(new StartCall(bookingId, HttpContext.Caller().AccountId, Side.Provider), HttpContext.RequestAborted));

    /// <summary>listJobCalls.</summary>
    [HttpGet("jobs/{bookingId}/calls")]
    public Task<CallListView> List(Guid bookingId) =>
        mediator.Send(new ListCalls(bookingId, HttpContext.Caller().AccountId, Side.Provider), HttpContext.RequestAborted);

    /// <summary>answerProviderCall.</summary>
    [HttpPost("calls/{callId}/answer")]
    public Task<CallSessionView> Answer(Guid callId) =>
        mediator.Send(new AnswerCall(callId, HttpContext.Caller().AccountId), HttpContext.RequestAborted);

    /// <summary>endProviderCall.</summary>
    [HttpPost("calls/{callId}/end")]
    public Task<CallView> End(Guid callId) =>
        mediator.Send(new EndCall(callId, HttpContext.Caller().AccountId), HttpContext.RequestAborted);
}
