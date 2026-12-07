using PAO.Core.Areas.Notification.Repositories;
using PAO.Core.Areas.Notification.Services;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Features.Campaigns.Queries;

/// <summary>The newest 50 campaigns, scheduled and sent (A16).</summary>
public sealed record ListCampaigns : IQuery<CampaignListView>;

/// <summary>Answers <see cref="ListCampaigns"/>.</summary>
public sealed class ListCampaignsHandler(InboxRepository repository) : IRequestHandler<ListCampaigns, CampaignListView>
{
    /// <inheritdoc />
    public async Task<CampaignListView> Handle(ListCampaigns request, CancellationToken cancellationToken) =>
        new() { Items = [.. (await repository.Campaigns(50, cancellationToken)).Select(CampaignRules.View)] };
}
