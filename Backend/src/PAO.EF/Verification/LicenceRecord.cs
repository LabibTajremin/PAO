using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Verification;

/// <summary>A row of `verification.licences`: a partner's licence for one service (ADR-0050).</summary>
public sealed class LicenceRecord
{
    /// <summary>The partner.</summary>
    public Guid ProviderId { get; set; }
    /// <summary>The service it is for.</summary>
    public Guid ServiceId { get; set; }
    /// <summary>The licence type the service asked for when it was saved.</summary>
    public Guid LicenceTypeId { get; set; }
    /// <summary>The number as the partner typed it.</summary>
    public required string Number { get; set; }
    /// <summary>The last day it is valid.</summary>
    public DateOnly ExpiresOn { get; set; }
    /// <summary>The photos, in the order taken.</summary>
    public required Guid[] MediaIds { get; set; }
    /// <summary>`pending`, `approved` or `rejected`.</summary>
    public required string Status { get; set; }
    /// <summary>Why it was rejected.</summary>
    public string? RejectionReason { get; set; }
    /// <summary>The last reminder threshold sent (30, 7, 1), 0 once the expiry notice went out.</summary>
    public int? RemindedDays { get; set; }
    /// <summary>When the last reminder went out.</summary>
    public DateOnly? RemindedOn { get; set; }
    /// <summary>When it was last saved.</summary>
    public DateTimeOffset UpdatedAt { get; set; }
}

/// <summary>Maps <see cref="LicenceRecord"/> to `verification.licences`.</summary>
public sealed class LicenceConfiguration : IEntityTypeConfiguration<LicenceRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<LicenceRecord> builder)
    {
        builder.ToTable("licences", Schemas.Verification);
        builder.HasKey(l => new { l.ProviderId, l.ServiceId });
    }
}
