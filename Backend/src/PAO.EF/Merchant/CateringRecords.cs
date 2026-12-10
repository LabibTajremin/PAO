using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Merchant;

/// <summary>A row of `provider.caterer_profiles` (M38; ADR-0051).</summary>
public sealed class CatererProfileRecord
{
    /// <summary>The caterer.</summary>
    public Guid ProviderId { get; set; }
    /// <summary>Caters office lunches.</summary>
    public bool Office { get; set; }
    /// <summary>Caters parties.</summary>
    public bool Party { get; set; }
    /// <summary>The days, 0 being Sunday.</summary>
    public required short[] Days { get; set; }
    /// <summary>How far from the home base.</summary>
    public int RadiusKm { get; set; }
    /// <summary>The fewest boxes per office order.</summary>
    public int MinBoxes { get; set; }
    /// <summary>The fewest guests per party.</summary>
    public int MinGuests { get; set; }
}

/// <summary>A row of `provider.menu_photos` (M39, A14; ADR-0051).</summary>
public sealed class MenuPhotoRecord
{
    /// <summary>The id.</summary>
    public Guid Id { get; set; }
    /// <summary>The caterer.</summary>
    public Guid ProviderId { get; set; }
    /// <summary>The upload.</summary>
    public Guid MediaId { get; set; }
    /// <summary>`pending`, `approved` or `rejected`.</summary>
    public required string Status { get; set; }
    /// <summary>Why it was not approved.</summary>
    public string? RejectionReason { get; set; }
    /// <summary>When it was added.</summary>
    public DateTimeOffset CreatedAt { get; set; }
}

/// <summary>Maps the catering tables.</summary>
public sealed class CateringConfigurations : IEntityTypeConfiguration<CatererProfileRecord>, IEntityTypeConfiguration<MenuPhotoRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<CatererProfileRecord> builder)
    {
        builder.ToTable("caterer_profiles", Schemas.Merchant);
        builder.HasKey(c => c.ProviderId);
    }

    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<MenuPhotoRecord> builder)
    {
        builder.ToTable("menu_photos", Schemas.Merchant);
        builder.HasKey(p => p.Id);
    }
}
