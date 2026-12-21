using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Notification;

/// <summary>A row of `notification.inbox_campaigns`: one offer or message an admin sends (A16).</summary>
public sealed class CampaignRecord
{
    /// <summary>The id.</summary>
    public Guid Id { get; set; }
    /// <summary>`offer` or `message`.</summary>
    public required string Kind { get; set; }
    /// <summary>The title, placeholders unfilled.</summary>
    public required string Title { get; set; }
    /// <summary>The body, placeholders unfilled.</summary>
    public required string Body { get; set; }
    /// <summary>The offer's discount in percent.</summary>
    public int? DiscountPercent { get; set; }
    /// <summary>The most an offer takes off, in paisa.</summary>
    public long? DiscountCapPaisa { get; set; }
    /// <summary>What each personal code starts with.</summary>
    public string? CodePrefix { get; set; }
    /// <summary>How many days an offer stays usable after it arrives.</summary>
    public int? OfferDays { get; set; }
    /// <summary>`one`, `segment` or `all`.</summary>
    public required string Audience { get; set; }
    /// <summary>The one customer.</summary>
    public Guid? CustomerId { get; set; }
    /// <summary>Segment: customers who booked this service.</summary>
    public Guid? ServiceId { get; set; }
    /// <summary>Segment: booked in any of these areas.</summary>
    public string[] Areas { get; set; } = [];
    /// <summary>Segment: customers whose last booking is at least this many days old.</summary>
    public int? IdleDays { get; set; }
    /// <summary>Whether a push goes out too.</summary>
    public bool Push { get; set; }
    /// <summary>When it goes out.</summary>
    public DateTimeOffset SendAt { get; set; }
    /// <summary>`scheduled` or `sent`.</summary>
    public required string Status { get; set; }
    /// <summary>How many customers got it.</summary>
    public int Recipients { get; set; }
    /// <summary>The admin who made it.</summary>
    public Guid CreatedBy { get; set; }
    /// <summary>When it was made.</summary>
    public DateTimeOffset CreatedAt { get; set; }
    /// <summary>When it went out.</summary>
    public DateTimeOffset? SentAt { get; set; }
}

/// <summary>A row of `notification.inbox_messages`: one customer's copy of a campaign (C75).</summary>
public sealed class InboxMessageRecord
{
    /// <summary>The id.</summary>
    public Guid Id { get; set; }
    /// <summary>The customer.</summary>
    public Guid RecipientId { get; set; }
    /// <summary>The campaign it came from.</summary>
    public Guid CampaignId { get; set; }
    /// <summary>`offer` or `message`.</summary>
    public required string Kind { get; set; }
    /// <summary>The title, placeholders filled.</summary>
    public required string Title { get; set; }
    /// <summary>The body, placeholders filled.</summary>
    public required string Body { get; set; }
    /// <summary>The customer's own single-use code.</summary>
    public string? Code { get; set; }
    /// <summary>The discount in percent.</summary>
    public int? DiscountPercent { get; set; }
    /// <summary>The most it takes off, in paisa.</summary>
    public long? DiscountCapPaisa { get; set; }
    /// <summary>When the offer ends.</summary>
    public DateTimeOffset? ExpiresAt { get; set; }
    /// <summary>When the code was used.</summary>
    public DateTimeOffset? UsedAt { get; set; }
    /// <summary>When it was read.</summary>
    public DateTimeOffset? ReadAt { get; set; }
    /// <summary>When it arrived.</summary>
    public DateTimeOffset CreatedAt { get; set; }
}

/// <summary>Maps <see cref="CampaignRecord"/> to `notification.inbox_campaigns`.</summary>
public sealed class CampaignConfiguration : IEntityTypeConfiguration<CampaignRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<CampaignRecord> builder)
    {
        builder.ToTable("inbox_campaigns", Schemas.Notification);
        builder.HasKey(c => c.Id);
    }
}

/// <summary>Maps <see cref="InboxMessageRecord"/> to `notification.inbox_messages`.</summary>
public sealed class InboxMessageConfiguration : IEntityTypeConfiguration<InboxMessageRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<InboxMessageRecord> builder)
    {
        builder.ToTable("inbox_messages", Schemas.Notification);
        builder.HasKey(m => m.Id);
    }
}
