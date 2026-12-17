using PAO.Core.Areas.Notification.Repositories;
using PAO.Core.Areas.Notification.Services;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Errors;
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
        // A minute's grace keeps a "send now" from a browser with a slightly fast clock valid.
        var past = request.Input.SendAt is { } at && at < clock.Now.AddMinutes(-1);
        if (!CampaignRules.IsValid(request.Input) || past)
        {
            throw new DomainException(NotificationReasons.Invalid);
        }
        var record = CampaignRules.Record(request.Input, ids.NewId(), request.Admin, clock.Now);
        await repository.AddCampaign(record, cancellationToken);
        return CampaignRules.View(record);
    }
}

/// <summary>Answers <see cref="SendDueCampaigns"/>.</summary>
public sealed class SendDueCampaignsHandler(CampaignSender sender) : IRequestHandler<SendDueCampaigns, int>
{
    /// <inheritdoc />
    public Task<int> Handle(SendDueCampaigns request, CancellationToken cancellationToken) => sender.SendDue(cancellationToken);
}
