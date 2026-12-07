using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Catalog;

/// <summary>A row of `catalog.home_tiles`.</summary>
public sealed class HomeTileRecord
{
    /// <summary>`customer` or `partner`.</summary>
    public required string App { get; set; }
    /// <summary>The service id (customer) or the screen key (partner).</summary>
    public required string TileKey { get; set; }
    /// <summary>The position, from 1.</summary>
    public int Ordinal { get; set; }
    /// <summary>Whether the tile shows on home.</summary>
    public bool Visible { get; set; }
    /// <summary>`promo`, `most_booked`, `new` or `custom`; null for none.</summary>
    public string? BadgeKind { get; set; }
    /// <summary>The English text of a custom badge.</summary>
    public string? BadgeTextEn { get; set; }
    /// <summary>The Bangla text of a custom badge.</summary>
    public string? BadgeTextBn { get; set; }
}

/// <summary>Maps <see cref="HomeTileRecord"/> to `catalog.home_tiles`.</summary>
public sealed class HomeTileConfiguration : IEntityTypeConfiguration<HomeTileRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<HomeTileRecord> builder)
    {
        builder.ToTable("home_tiles", Schemas.Catalog);
        builder.HasKey(t => new { t.App, t.TileKey });
    }
}
