using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Catalog.Features.HomeLayout.Commands;
using PAO.Core.Areas.Catalog.Features.HomeLayout.Queries;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Controllers;

/// <summary>The customer home tiles (C07).</summary>
[ApiController]
[Area("Catalog")]
[Route("v1/customer/home/layout")]
[ErrorMap(typeof(CatalogErrorMap))]
public sealed class CustomerHomeLayoutController(IMediator mediator) : ControllerBase
{
    /// <summary>getCustomerHomeLayout.</summary>
    [HttpGet]
    [AllUserType(Permission = "catalog:read")]
    public Task<HomeLayoutView> Get() => mediator.Send(new GetHomeLayout(HomeApps.Customer), HttpContext.RequestAborted);
}

/// <summary>The partner home tiles (M15).</summary>
[ApiController]
[Area("Catalog")]
[Route("v1/provider/home/layout")]
[ErrorMap(typeof(CatalogErrorMap))]
public sealed class MerchantHomeLayoutController(IMediator mediator) : ControllerBase
{
    /// <summary>getProviderHomeLayout.</summary>
    [HttpGet]
    [AllUserType(Permission = "catalog:read")]
    public Task<HomeLayoutView> Get() => mediator.Send(new GetHomeLayout(HomeApps.Partner), HttpContext.RequestAborted);
}

/// <summary>Home layout of both apps for admins (A15, A15b); `app` is `customer` or `partner`.</summary>
[ApiController]
[Area("Catalog")]
[Route("v1/admin/home/layout/{app}")]
[ErrorMap(typeof(CatalogErrorMap))]
[Admin(Permission = "catalog:manage")]
public sealed class AdminHomeLayoutController(IMediator mediator) : ControllerBase
{
    /// <summary>getAdminHomeLayout.</summary>
    [HttpGet]
    public Task<HomeLayoutInput> Get(string app) => mediator.Send(new GetAdminHomeLayout(app), HttpContext.RequestAborted);

    /// <summary>saveHomeLayout.</summary>
    [HttpPut]
    public Task<HomeLayoutInput> Save(string app, [FromBody] HomeLayoutInput body) =>
        mediator.Send(new SaveHomeLayout(app, body), HttpContext.RequestAborted);
}
