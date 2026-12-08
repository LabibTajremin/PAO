using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Booking;

/// <summary>A row of `booking.calls`: one in-app call about a booking (ADR-0053).</summary>
public sealed class CallRecord
{
    /// <summary>The id, also the LiveKit room name's suffix.</summary>
    public Guid Id { get; set; }
    /// <summary>The booking.</summary>
    public Guid BookingId { get; set; }
    /// <summary>The account that called.</summary>
    public Guid CallerId { get; set; }
    /// <summary>The account called.</summary>
    public Guid CalleeId { get; set; }
    /// <summary>`customer` or `provider`.</summary>
    public required string CallerSide { get; set; }
    /// <summary>`ringing`, `answered`, `ended`, `missed` or `declined`.</summary>
    public required string Status { get; set; }
    /// <summary>When it started ringing.</summary>
    public DateTimeOffset StartedAt { get; set; }
    /// <summary>When it was answered.</summary>
    public DateTimeOffset? AnsweredAt { get; set; }
    /// <summary>When it ended.</summary>
    public DateTimeOffset? EndedAt { get; set; }
}

/// <summary>Maps <see cref="CallRecord"/> to `booking.calls`.</summary>
public sealed class CallConfiguration : IEntityTypeConfiguration<CallRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<CallRecord> builder)
    {
        builder.ToTable("calls", Schemas.Booking);
        builder.HasKey(c => c.Id);
    }
}
