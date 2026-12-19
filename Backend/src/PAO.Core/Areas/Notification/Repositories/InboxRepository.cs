using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Notification;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Notification.Repositories;

/// <summary>Stores campaigns and each customer's copy of them (`notification.inbox_*`).</summary>
public sealed class InboxRepository(PaoDbContext db)
{
    /// <summary>A customer's inbox, newest first, optionally of one kind, after the keyset position `before`.</summary>
    public async Task<IReadOnlyList<InboxMessageRecord>> List(Guid recipient, string? kind, (DateTimeOffset At, Guid Id)? before, int limit, CancellationToken cancellationToken)
    {
        var rows = before is { } b
            ? db.Set<InboxMessageRecord>().FromSql($"""
                SELECT * FROM notification.inbox_messages
                WHERE recipient_id = {recipient} AND (created_at, id) < ({b.At}, {b.Id})
                """)
            : db.Set<InboxMessageRecord>().Where(m => m.RecipientId == recipient);
        if (kind is not null)
        {
            rows = rows.Where(m => m.Kind == kind);
        }
        return await rows.OrderByDescending(m => m.CreatedAt).ThenByDescending(m => m.Id).Take(limit).AsNoTracking().ToListAsync(cancellationToken);
    }

    /// <summary>How many entries of every kind are unread.</summary>
    public Task<int> Unread(Guid recipient, CancellationToken cancellationToken) =>
        db.Set<InboxMessageRecord>().CountAsync(m => m.RecipientId == recipient && m.ReadAt == null, cancellationToken);

    /// <summary>Marks one entry read, keeping the first read time; `notification.not_found` when it is not theirs.</summary>
    public async Task MarkRead(Guid recipient, Guid id, DateTimeOffset at, CancellationToken cancellationToken)
    {
        var changed = await db.Set<InboxMessageRecord>().Where(m => m.Id == id && m.RecipientId == recipient)
            .ExecuteUpdateAsync(u => u.SetProperty(m => m.ReadAt, m => m.ReadAt ?? at), cancellationToken);
        if (changed == 0)
        {
            throw new DomainException(NotificationReasons.NotFound);
        }
    }

    /// <summary>Stores a new campaign.</summary>
    public async Task AddCampaign(CampaignRecord c, CancellationToken cancellationToken)
    {
        db.Add(c);
        await db.SaveChangesAsync(cancellationToken);
        db.Entry(c).State = EntityState.Detached;
    }

    /// <summary>One campaign, or null.</summary>
    public Task<CampaignRecord?> Campaign(Guid id, CancellationToken cancellationToken) =>
        db.Set<CampaignRecord>().AsNoTracking().FirstOrDefaultAsync(c => c.Id == id, cancellationToken);

    /// <summary>Writes an edited campaign over the stored one.</summary>
    public async Task ReplaceCampaign(CampaignRecord c, CancellationToken cancellationToken)
    {
        db.Update(c);
        await db.SaveChangesAsync(cancellationToken);
        db.Entry(c).State = EntityState.Detached;
    }

    /// <summary>Deletes a campaign.</summary>
    public Task RemoveCampaign(Guid id, CancellationToken cancellationToken) =>
        db.Set<CampaignRecord>().Where(c => c.Id == id).ExecuteDeleteAsync(cancellationToken);

    /// <summary>The newest campaigns.</summary>
    public async Task<IReadOnlyList<CampaignRecord>> Campaigns(int limit, CancellationToken cancellationToken) =>
        await db.Set<CampaignRecord>().AsNoTracking().OrderByDescending(c => c.CreatedAt).ThenByDescending(c => c.Id).Take(limit).ToListAsync(cancellationToken);

    /// <summary>Scheduled campaigns whose time has come, oldest first.</summary>
    public async Task<IReadOnlyList<CampaignRecord>> Due(DateTimeOffset now, int limit, CancellationToken cancellationToken) =>
        await db.Set<CampaignRecord>().AsNoTracking().Where(c => c.Status == "scheduled" && c.SendAt <= now)
            .OrderBy(c => c.SendAt).ThenBy(c => c.Id).Take(limit).ToListAsync(cancellationToken);

    /// <summary>Stores one customer's copy; false when they already have one, so a retried send skips them.</summary>
    public async Task<bool> Deliver(InboxMessageRecord m, CancellationToken cancellationToken) =>
        await db.Database.ExecuteSqlAsync($"""
            INSERT INTO notification.inbox_messages
                (id, recipient_id, campaign_id, kind, title, body, code, discount_percent, discount_cap_paisa, expires_at, created_at)
            VALUES ({m.Id}, {m.RecipientId}, {m.CampaignId}, {m.Kind}, {m.Title}, {m.Body}, {m.Code}, {m.DiscountPercent},
                {m.DiscountCapPaisa}, {m.ExpiresAt}, {m.CreatedAt})
            ON CONFLICT (campaign_id, recipient_id) DO NOTHING
            """, cancellationToken) == 1;

    /// <summary>Marks a campaign sent with the number of customers who have it.</summary>
    public Task MarkSent(Guid id, DateTimeOffset at, CancellationToken cancellationToken) =>
        db.Database.ExecuteSqlAsync($"""
            UPDATE notification.inbox_campaigns
            SET status = 'sent', sent_at = {at},
                recipients = (SELECT count(*) FROM notification.inbox_messages WHERE campaign_id = {id})
            WHERE id = {id}
            """, cancellationToken);

    /// <summary>Erases a customer's inbox (PRD §11).</summary>
    public Task Forget(Guid account, CancellationToken cancellationToken) =>
        db.Set<InboxMessageRecord>().Where(m => m.RecipientId == account).ExecuteDeleteAsync(cancellationToken);
}
