using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Catalog;

/// <summary>A row of `catalog.licence_types` (ADR-0050).</summary>
public sealed class LicenceTypeRecord
{
    /// <summary>The id.</summary>
    public Guid Id { get; set; }
    /// <summary>The English name.</summary>
    public required string NameEn { get; set; }
    /// <summary>The Bangla name.</summary>
    public required string NameBn { get; set; }
    /// <summary>Whether services may still ask for it.</summary>
    public bool Active { get; set; }
    /// <summary>Who issues it, in English; null when not given.</summary>
    public string? IssuedByEn { get; set; }
    /// <summary>Who issues it, in Bangla; null when not given.</summary>
    public string? IssuedByBn { get; set; }
    /// <summary>Whether partners type the licence number.</summary>
    public bool AsksNumber { get; set; }
    /// <summary>Whether partners type the last valid day.</summary>
    public bool AsksExpiry { get; set; }
}

/// <summary>Maps <see cref="LicenceTypeRecord"/> to `catalog.licence_types`.</summary>
public sealed class LicenceTypeConfiguration : IEntityTypeConfiguration<LicenceTypeRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<LicenceTypeRecord> builder)
    {
        builder.ToTable("licence_types", Schemas.Catalog);
        builder.HasKey(t => t.Id);
    }
}
