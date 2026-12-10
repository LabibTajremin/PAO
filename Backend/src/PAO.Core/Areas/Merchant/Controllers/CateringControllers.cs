using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Merchant.Features.Catering;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Errors;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Merchant.Controllers;

/// <summary>The caterer setup and menu photos of the partner (M38, M39; ADR-0051).</summary>
[ApiController]
[Area("Merchant")]
[Route("v1/provider/catering")]
[ErrorMap(typeof(MerchantErrorMap))]
[Merchant(Permission = "provider:manage:own")]
public sealed class CateringController(IMediator mediator) : ControllerBase
{
    private Guid Me => HttpContext.Caller().AccountId;

    /// <summary>getCatererSetup.</summary>
    [HttpGet]
    public Task<CatererSetupView> Get() => mediator.Send(new GetCatererSetup(Me), HttpContext.RequestAborted);

    /// <summary>saveCatererSetup.</summary>
    [HttpPut]
    public Task<CatererSetupView> Save([FromBody] CatererSetupInput body) => mediator.Send(new SaveCatererSetup(Me, body), HttpContext.RequestAborted);

    /// <summary>listMyMenuPhotos.</summary>
    [HttpGet("photos")]
    public Task<MenuPhotoListView> Photos() => mediator.Send(new ListMenuPhotos(Me), HttpContext.RequestAborted);

    /// <summary>addMenuPhotos.</summary>
    [HttpPost("photos")]
    public async Task<IActionResult> Add([FromBody] MenuPhotosInput body) =>
        StatusCode(201, await mediator.Send(new AddMenuPhotos(Me, body), HttpContext.RequestAborted));

    /// <summary>deleteMenuPhoto.</summary>
    [HttpDelete("photos/{photoId}")]
    public Task<MenuPhotoListView> Remove(Guid photoId) => mediator.Send(new RemoveMenuPhoto(Me, photoId), HttpContext.RequestAborted);
}

/// <summary>Menu photo review (A14; ADR-0051).</summary>
[ApiController]
[Area("Merchant")]
[Route("v1/admin/menu-photos")]
[ErrorMap(typeof(MerchantErrorMap))]
[Admin(Permission = "verification:review")]
public sealed class MenuPhotoReviewController(IMediator mediator) : ControllerBase
{
    private static readonly string[] States = [MenuPhotoStatus.Pending, MenuPhotoStatus.Approved, MenuPhotoStatus.Rejected];

    private Guid Me => HttpContext.Caller().AccountId;

    /// <summary>listMenuPhotos.</summary>
    [HttpGet]
    public Task<MenuPhotoListView> List([FromQuery] string? status)
    {
        var state = status ?? MenuPhotoStatus.Pending;
        return States.Contains(state)
            ? mediator.Send(new ReviewMenuPhotos(Me, state), HttpContext.RequestAborted)
            : throw new DomainException(MerchantReasons.Invalid);
    }

    /// <summary>approveMenuPhoto.</summary>
    [HttpPost("{photoId}/approve")]
    public Task<MenuPhotoView> Approve(Guid photoId) => mediator.Send(new DecideMenuPhoto(Me, photoId, true, null), HttpContext.RequestAborted);

    /// <summary>rejectMenuPhoto.</summary>
    [HttpPost("{photoId}/reject")]
    public Task<MenuPhotoView> Reject(Guid photoId, [FromBody] MenuPhotoRejectionInput body) =>
        mediator.Send(new DecideMenuPhoto(Me, photoId, false, body.Reason), HttpContext.RequestAborted);
}
