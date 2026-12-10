using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Notification.Features.Campaigns.Commands;
using PAO.Core.Areas.Notification.Features.Campaigns.Queries;
using PAO.Core.Areas.Notification.Features.Inbox.Commands;
using PAO.Core.Areas.Notification.Features.Inbox.Queries;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Controllers;

/// <summary>The customer's inbox of offers and messages (C75).</summary>
[ApiController]
[Area("Notification")]
[Route("v1/customer/inbox")]
[ErrorMap(typeof(NotificationErrorMap))]
public sealed class CustomerInboxController(IMediator mediator) : ControllerBase
{
    /// <summary>List the caller's inbox, all or one kind.</summary>
    [HttpGet]
    [AllUserType(Permission = "notification:read:own")]
    public Task<InboxListView> List([FromQuery] string? kind, [FromQuery] string? cursor, [FromQuery] int? limit) =>
        mediator.Send(new ListInbox(HttpContext.Caller().AccountId, kind, cursor, limit), HttpContext.RequestAborted);

    /// <summary>Mark one entry read.</summary>
    [HttpPost("{messageId}/read")]
    [AllUserType(Permission = "notification:read:own")]
    public async Task<IActionResult> Read(Guid messageId)
    {
        await mediator.Send(new MarkInboxRead(HttpContext.Caller().AccountId, messageId), HttpContext.RequestAborted);
        return NoContent();
    }
}

/// <summary>Offers and messages admins send to customers (A16).</summary>
[ApiController]
[Area("Notification")]
[Route("v1/admin/campaigns")]
[ErrorMap(typeof(NotificationErrorMap))]
[Admin(Permission = "campaign:manage")]
public sealed class AdminCampaignsController(IMediator mediator) : ControllerBase
{
    /// <summary>The newest campaigns.</summary>
    [HttpGet]
    public Task<CampaignListView> List() => mediator.Send(new ListCampaigns(), HttpContext.RequestAborted);

    /// <summary>Schedule a campaign; it goes out within a minute of its time.</summary>
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] CampaignInput body) =>
        StatusCode(201, await mediator.Send(new CreateCampaign(HttpContext.Caller().AccountId, body), HttpContext.RequestAborted));
}
