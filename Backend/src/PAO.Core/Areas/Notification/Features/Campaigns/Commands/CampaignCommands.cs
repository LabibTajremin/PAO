using PAO.Core.Areas.Notification.Repositories;
using PAO.Core.Areas.Notification.Services;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Features.Campaigns.Commands;

/// <summary>Schedules an offer or message (A16); `notification.invalid` when the input breaks a rule.</summary>
public sealed record CreateCampaign(Guid Admin, CampaignInput Input) : ICommand<CampaignView>;

/// <summary>Answers <see cref="CreateCampaign"/>; the worker sends it within a minute of its time.</summary>
public sealed class CreateCampaignHandler(InboxRepository repository, IClock clock, IIdGenerator ids) : IRequestHandler<CreateCampaign, CampaignView>
{
    /// <inheritdoc />
    public async Task<CampaignView> Handle(CreateCampaign request, CancellationToken cancellationToken)
    {
        CampaignGuards.Check(request.Input, clock.Now);
        var record = CampaignRules.Record(request.Input, ids.NewId(), request.Admin, clock.Now);
        await repository.AddCampaign(record, cancellationToken);
        return CampaignRules.View(record);
    }
}

/// <summary>
/// Rewrites a draft or scheduled campaign (A16); `notification.not_found` when there is none and
/// `notification.campaign_sent` once it has gone out or its time has come.
/// </summary>
public sealed record UpdateCampaign(Guid Id, CampaignInput Input) : ICommand<CampaignView>;

/// <summary>Answers <see cref="UpdateCampaign"/>, keeping who made it and when.</summary>
public sealed class UpdateCampaignHandler(InboxRepository repository, IClock clock) : IRequestHandler<UpdateCampaign, CampaignView>
{
    /// <inheritdoc />
    public async Task<CampaignView> Handle(UpdateCampaign request, CancellationToken cancellationToken)
    {
        var stored = await CampaignGuards.Unsent(repository, request.Id, clock.Now, cancellationToken);
        CampaignGuards.Check(request.Input, clock.Now);
        var record = CampaignRules.Record(request.Input, stored.Id, stored.CreatedBy, clock.Now);
        record.CreatedAt = stored.CreatedAt;
        await repository.ReplaceCampaign(record, cancellationToken);
        return CampaignRules.View(record);
    }
}

/// <summary>Deletes a draft or scheduled campaign (A16), with the same refusals as <see cref="UpdateCampaign"/>.</summary>
public sealed record DeleteCampaign(Guid Id) : ICommand<bool>;

/// <summary>Answers <see cref="DeleteCampaign"/>.</summary>
public sealed class DeleteCampaignHandler(InboxRepository repository, IClock clock) : IRequestHandler<DeleteCampaign, bool>
{
    /// <inheritdoc />
    public async Task<bool> Handle(DeleteCampaign request, CancellationToken cancellationToken)
    {
        await CampaignGuards.Unsent(repository, request.Id, clock.Now, cancellationToken);
        await repository.RemoveCampaign(request.Id, cancellationToken);
        return true;
    }
}

/// <summary>Answers <see cref="SendDueCampaigns"/>.</summary>
public sealed class SendDueCampaignsHandler(CampaignSender sender) : IRequestHandler<SendDueCampaigns, int>
{
    /// <inheritdoc />
    public Task<int> Handle(SendDueCampaigns request, CancellationToken cancellationToken) => sender.SendDue(cancellationToken);
}
