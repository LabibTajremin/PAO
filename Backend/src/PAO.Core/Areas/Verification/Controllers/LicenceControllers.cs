using Microsoft.AspNetCore.Mvc;
using PAO.Core.Areas.Verification.Features.Licences;
using PAO.Infrastructure.Http.Authorization;
using PAO.Infrastructure.Http.Errors;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Verification.Controllers;

/// <summary>The partner's licences per service (M31, M09b; ADR-0050).</summary>
[ApiController]
[Area("Verification")]
[Route("v1/provider/licences")]
[ErrorMap(typeof(VerificationErrorMap))]
[Merchant(Permission = "provider:manage:own")]
public sealed class ProviderLicencesController(IMediator mediator) : ControllerBase
{
    /// <summary>listMyLicences.</summary>
    [HttpGet]
    public Task<LicenceListView> List() =>
        mediator.Send(new ListLicences(HttpContext.Caller().AccountId), HttpContext.RequestAborted);

    /// <summary>saveLicence.</summary>
    [HttpPut("{serviceId}")]
    public Task<LicenceListView> Save(Guid serviceId, [FromBody] LicenceInput body) =>
        mediator.Send(new SaveLicence(HttpContext.Caller().AccountId, serviceId, body), HttpContext.RequestAborted);
}

/// <summary>Licence review next to the photos (A13; ADR-0050).</summary>
[ApiController]
[Area("Verification")]
[Route("v1/admin/verifications/{providerId}/licences")]
[ErrorMap(typeof(VerificationErrorMap))]
[Admin(Permission = "verification:review")]
public sealed class LicenceReviewController(IMediator mediator) : ControllerBase
{
    /// <summary>listProviderLicences.</summary>
    [HttpGet]
    public Task<LicenceListView> List(Guid providerId) =>
        mediator.Send(new ListLicences(providerId), HttpContext.RequestAborted);

    /// <summary>approveLicence.</summary>
    [HttpPost("{serviceId}/approve")]
    public Task<LicenceListView> Approve(Guid providerId, Guid serviceId) =>
        mediator.Send(new DecideLicence(providerId, serviceId, true, null), HttpContext.RequestAborted);

    /// <summary>rejectLicence.</summary>
    [HttpPost("{serviceId}/reject")]
    public Task<LicenceListView> Reject(Guid providerId, Guid serviceId, [FromBody] RejectionInput body) =>
        mediator.Send(new DecideLicence(providerId, serviceId, false, body.Reason), HttpContext.RequestAborted);
}
