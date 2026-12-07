using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Catalog.Features.LicenceTypes;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Controllers;

/// <summary>Licence types the services may ask for (ADR-0050).</summary>
[ApiController]
[Area("Catalog")]
[Route("v1/admin/catalog/licence-types")]
[ErrorMap(typeof(CatalogErrorMap))]
[Admin(Permission = "catalog:manage")]
public sealed class AdminLicenceTypesController(IMediator mediator) : ControllerBase
{
    /// <summary>listLicenceTypes.</summary>
    [HttpGet]
    public Task<LicenceTypeListView> List() => mediator.Send(new ListLicenceTypes(), HttpContext.RequestAborted);

    /// <summary>createLicenceType.</summary>
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] LicenceTypeInput body) =>
        StatusCode(201, await mediator.Send(new SaveLicenceType(null, body), HttpContext.RequestAborted));

    /// <summary>updateLicenceType.</summary>
    [HttpPut("{licenceTypeId}")]
    public Task<LicenceTypeView> Update(Guid licenceTypeId, [FromBody] LicenceTypeInput body) =>
        mediator.Send(new SaveLicenceType(licenceTypeId, body), HttpContext.RequestAborted);
}
