using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Booking.Features.Discovery.Queries;
using PAO.Core.Areas.Booking.Features.Shopping;
using PAO.Core.Areas.Booking.Services;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Booking.Controllers;

/// <summary>A customer's Bazar orders (C71; ADR-0051).</summary>
[ApiController]
[Area("Booking")]
[Route("v1/customer")]
[ErrorMap(typeof(BookingErrorMap))]
public sealed class CustomerShoppingController(IMediator mediator) : ControllerBase
{
    /// <summary>createBazarOrder.</summary>
    [HttpPost("bazar-orders")]
    [Customer(Permission = "booking:create")]
    public async Task<IActionResult> Order([FromHeader(Name = "Idempotency-Key")] string? key, [FromBody] BazarOrderInput body) =>
        StatusCode(201, await mediator.Send(new CreateBazarOrder(HttpContext.Caller().AccountId, key ?? string.Empty, body), HttpContext.RequestAborted));

    /// <summary>getBookingShoppingList.</summary>
    [HttpGet("bookings/{bookingId}/shopping-list")]
    [Customer(Permission = "booking:read:own")]
    public Task<ShoppingListView> List(Guid bookingId) =>
        mediator.Send(new GetShoppingList(bookingId, HttpContext.Caller().AccountId, Side.Customer), HttpContext.RequestAborted);
}

/// <summary>The shopper's view of a Bazar job and its receipt (ADR-0051).</summary>
[ApiController]
[Area("Booking")]
[Route("v1/provider/jobs/{bookingId}")]
[ErrorMap(typeof(BookingErrorMap))]
public sealed class ProviderShoppingController(IMediator mediator) : ControllerBase
{
    /// <summary>getJobShoppingList.</summary>
    [HttpGet("shopping-list")]
    [Merchant(Permission = "job:read:own")]
    public Task<ShoppingListView> List(Guid bookingId) =>
        mediator.Send(new GetShoppingList(bookingId, HttpContext.Caller().AccountId, Side.Provider), HttpContext.RequestAborted);

    /// <summary>saveShoppingReceipt.</summary>
    [HttpPut("shopping-receipt")]
    [Merchant(Permission = "job:progress")]
    public Task<ShoppingListView> Receipt(Guid bookingId, [FromBody] ShoppingReceiptInput body) =>
        mediator.Send(new SaveShoppingReceipt(bookingId, HttpContext.Caller().AccountId, body), HttpContext.RequestAborted);
}

/// <summary>Caterers for an office lunch or a party (C72, C73; ADR-0051).</summary>
[ApiController]
[Area("Booking")]
[Route("v1/customer/caterers")]
[ErrorMap(typeof(BookingErrorMap))]
[Customer(Permission = "provider:browse")]
public sealed class CaterersController(IMediator mediator) : ControllerBase
{
    /// <summary>listCaterers.</summary>
    [HttpGet]
    public Task<CatererListView> List(
        [FromQuery] Guid serviceId, [FromQuery] Guid? addressId, [FromQuery] double? lat, [FromQuery] double? lng, [FromQuery] string? type, [FromQuery] int? day) =>
        mediator.Send(new FindCaterers(HttpContext.Caller().AccountId, Query(serviceId, addressId, lat, lng, type, day)), HttpContext.RequestAborted);

    /// <summary>getCaterer.</summary>
    [HttpGet("{providerId}")]
    public Task<CatererView> Get(Guid providerId, [FromQuery] Guid serviceId, [FromQuery] Guid? addressId, [FromQuery] double? lat, [FromQuery] double? lng) =>
        mediator.Send(new GetCaterer(HttpContext.Caller().AccountId, providerId, Query(serviceId, addressId, lat, lng, null, null)), HttpContext.RequestAborted);

    private static CatererQuery Query(Guid serviceId, Guid? addressId, double? lat, double? lng, string? type, int? day) =>
        new() { ServiceId = serviceId, AddressId = addressId, Lat = lat, Lng = lng, Type = type, Day = day };
}
