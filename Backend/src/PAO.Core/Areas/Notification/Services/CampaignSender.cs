using PAO.Core.Areas.Booking.Services.Shared;
using PAO.Core.Areas.Customer.Services.Shared;
using PAO.Core.Areas.Notification.Repositories;
using PAO.EF.Notification;
using PAO.Infrastructure.Data;
using PAO.Infrastructure.Push;
using PAO.Lib.Areas.Booking;
using PAO.Lib.Areas.Customer;
using PAO.Lib.Areas.Notification;

namespace PAO.Core.Areas.Notification.Services;

/// <summary>
/// Sends due campaigns: works out who gets each one, writes every customer's own copy and
/// pushes it when asked (A16). A send cut short is finished by the next run, because a
/// customer who has their copy is skipped.
/// </summary>
public sealed class CampaignSender(
    InboxRepository inbox, NotificationRepository devices, IServiceProvider services, IPushSender pusher, IClock clock, IIdGenerator ids, ILogger<CampaignSender> logger)
{
    private const int Page = 500;

    /// <summary>Sends up to five campaigns that are due; answers how many.</summary>
    public async Task<int> SendDue(CancellationToken cancellationToken)
    {
        var due = await inbox.Due(clock.Now, 5, cancellationToken);
        foreach (var campaign in due)
        {
            foreach (var (id, name) in await Recipients(campaign, cancellationToken))
            {
                var message = CampaignRules.Message(campaign, ids.NewId(), id, name, clock.Now);
                if (await inbox.Deliver(message, cancellationToken) && campaign.Push)
                {
                    await Push(message, cancellationToken);
                }
            }
            await inbox.MarkSent(campaign.Id, clock.Now, cancellationToken);
        }
        return due.Count;
    }

    /// <summary>The active customers a campaign selects, with their names.</summary>
    public async Task<IReadOnlyList<(Guid Id, string Name)>> Recipients(CampaignRecord c, CancellationToken cancellationToken)
    {
        if (c.Audience == CampaignAudience.Segment)
        {
            var segment = new BookingSegment { ServiceId = c.ServiceId, Area = c.Area, IdleDays = c.IdleDays };
            return [.. (await services.GetRequiredService<IBookingSharedService>().FindCustomers(segment, cancellationToken)).Select(b => (b.Id, b.Name))];
        }
        var customers = services.GetRequiredService<ICustomerSharedService>();
        var found = new List<(Guid, string)>();
        CustomerQuery query = new() { Id = c.CustomerId, Text = string.Empty, Status = "active", Limit = Page };
        while (true)
        {
            var page = await customers.SearchCustomers(query, cancellationToken);
            found.AddRange(page.Select(r => (r.Id, r.Name)));
            if (page.Count < Page)
            {
                return found;
            }
            query = query with { AfterAt = page[^1].CreatedAt, AfterId = page[^1].Id };
        }
    }

    // A failed push is logged, not retried: the inbox copy is what counts.
    private async Task Push(InboxMessageRecord m, CancellationToken cancellationToken)
    {
        var push = new PushMessage(m.Title, m.Body, new Dictionary<string, string> { ["type"] = "inbox", ["inboxId"] = m.Id.ToString() });
        foreach (var token in await devices.Tokens(m.RecipientId, NotificationApp.Customer, cancellationToken))
        {
            try
            {
                await pusher.Push(token, push, cancellationToken);
            }
            catch (InvalidPushTokenException)
            {
                await devices.DropToken(token, cancellationToken);
            }
            catch (Exception error) when (error is not OperationCanceledException)
            {
                logger.LogWarning(error, "campaign push failed");
            }
        }
    }
}
