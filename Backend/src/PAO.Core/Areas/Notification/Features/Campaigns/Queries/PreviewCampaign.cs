using PAO.Core.Areas.Notification.Services;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Notification.Features.Campaigns.Queries;

/// <summary>
/// How many customers a campaign would reach now, and the first one's copy (A16's live
/// preview); `notification.invalid` when the input breaks a rule. Nothing is stored.
/// </summary>
public sealed record PreviewCampaign(Guid Admin, CampaignInput Input) : IQuery<CampaignPreviewView>;

/// <summary>Answers <see cref="PreviewCampaign"/> with the same audience the sender would use.</summary>
public sealed class PreviewCampaignHandler(CampaignSender sender, IClock clock) : IRequestHandler<PreviewCampaign, CampaignPreviewView>
{
    /// <inheritdoc />
    public async Task<CampaignPreviewView> Handle(PreviewCampaign request, CancellationToken cancellationToken)
    {
        CampaignGuards.Check(request.Input, clock.Now);
        var campaign = CampaignRules.Record(request.Input, Guid.Empty, request.Admin, clock.Now);
        var targets = await sender.Recipients(campaign, cancellationToken);
        if (targets.Count == 0)
        {
            return new() { Matches = 0 };
        }
        // The copy is dated from the send time, so "Ends" matches what the customer will see.
        var copy = CampaignRules.Message(campaign, Guid.Empty, targets[0], campaign.SendAt);
        return new()
        {
            Matches = targets.Count,
            Sample = new()
            {
                Name = targets[0].Name,
                Title = copy.Title,
                Body = copy.Body,
                Code = copy.Code,
                ExpiresAt = copy.ExpiresAt,
            },
        };
    }
}
