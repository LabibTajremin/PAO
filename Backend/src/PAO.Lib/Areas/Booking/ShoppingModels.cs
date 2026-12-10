namespace PAO.Lib.Areas.Booking;

/// <summary>One thing to buy (`ShoppingItem`).</summary>
public sealed record ShoppingItem
{
    /// <summary>What to buy.</summary>
    public string Name { get; init; } = string.Empty;
    /// <summary>How much, as the customer wrote it.</summary>
    public string Quantity { get; init; } = string.Empty;
}

/// <summary>The `ShoppingListInput` body.</summary>
public sealed record ShoppingListInput
{
    /// <summary>One to forty items.</summary>
    public IReadOnlyList<ShoppingItem> Items { get; init; } = [];
    /// <summary>The most the shopper may spend.</summary>
    public long BudgetPaisa { get; init; }
    /// <summary>A photo of a handwritten list.</summary>
    public Guid? ListMediaId { get; init; }
}

/// <summary>The `BazarOrderInput` body (C71).</summary>
public sealed record BazarOrderInput
{
    /// <summary>The booking, with the shopper fee as its one item.</summary>
    public BookingCreateInput Booking { get; init; } = new();
    /// <summary>The list.</summary>
    public ShoppingListInput List { get; init; } = new();
}

/// <summary>The `ShoppingReceiptInput` body.</summary>
public sealed record ShoppingReceiptInput
{
    /// <summary>The receipt total; at most the budget.</summary>
    public long AmountPaisa { get; init; }
    /// <summary>One to five receipt photos.</summary>
    public IReadOnlyList<Guid> MediaIds { get; init; } = [];
}

/// <summary>The `ShoppingList` response.</summary>
public sealed record ShoppingListView
{
    /// <summary>The booking.</summary>
    public required Guid BookingId { get; init; }
    /// <summary>The items.</summary>
    public required IReadOnlyList<ShoppingItem> Items { get; init; }
    /// <summary>The budget.</summary>
    public required long BudgetPaisa { get; init; }
    /// <summary>A short-lived link to the handwritten list.</summary>
    public string? ListPhotoUrl { get; init; }
    /// <summary>The receipt total, once recorded.</summary>
    public long? ReceiptPaisa { get; init; }
    /// <summary>Short-lived links to the receipt photos.</summary>
    public required IReadOnlyList<string> ReceiptPhotoUrls { get; init; }
}
