using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace PAO.EF.Booking;

/// <summary>A row of `booking.shopping_lists`: the list, budget and receipt of a Bazar order (ADR-0051).</summary>
public sealed class ShoppingListRecord
{
    /// <summary>The booking.</summary>
    public Guid BookingId { get; set; }
    /// <summary>The items as JSON: `[{"name", "quantity"}]`.</summary>
    public required string Items { get; set; }
    /// <summary>The most the shopper may spend.</summary>
    public long BudgetPaisa { get; set; }
    /// <summary>A photo of a handwritten list.</summary>
    public Guid? ListMediaId { get; set; }
    /// <summary>The receipt total, once recorded.</summary>
    public long? ReceiptPaisa { get; set; }
    /// <summary>The receipt photos.</summary>
    public required Guid[] ReceiptMediaIds { get; set; }
}

/// <summary>Maps <see cref="ShoppingListRecord"/> to `booking.shopping_lists`.</summary>
public sealed class ShoppingListConfiguration : IEntityTypeConfiguration<ShoppingListRecord>
{
    /// <inheritdoc />
    public void Configure(EntityTypeBuilder<ShoppingListRecord> builder)
    {
        builder.ToTable("shopping_lists", Schemas.Booking);
        builder.HasKey(s => s.BookingId);
        builder.Property(s => s.Items).HasColumnType("jsonb");
    }
}
