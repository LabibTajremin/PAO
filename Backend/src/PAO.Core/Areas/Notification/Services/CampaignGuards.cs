using PAO.Core.Areas.Notification.Repositories;
using PAO.EF.Notification;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Notification.Services;

/// <summary>The refusals shared by the campaign commands (A16).</summary>
public static class CampaignGuards
{
    /// <summary>Refuses input that breaks a rule or asks for a time already past.</summary>
    public static void Check(CampaignInput input, DateTimeOffset now)
    {
        // A minute's grace keeps a "send now" from a browser with a slightly fast clock valid.
        var past = input.SendAt is { } at && at < now.AddMinutes(-1);
        if (!CampaignRules.IsValid(input) || past)
        {
            throw new DomainException(NotificationReasons.Invalid);
        }
    }

    /// <summary>
    /// The stored campaign while it can still change: not sent, and not a scheduled one whose
    /// time has come, since the worker may already be writing its copies.
    /// </summary>
    public static async Task<CampaignRecord> Unsent(InboxRepository repository, Guid id, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var stored = await repository.Campaign(id, cancellationToken) ?? throw new DomainException(NotificationReasons.NotFound);
        var waiting = stored.Status == CampaignRules.Draft || (stored.Status == CampaignRules.Scheduled && stored.SendAt > now);
        if (!waiting)
        {
            throw new DomainException(NotificationReasons.CampaignSent);
        }
        return stored;
    }
}
