using System.Text.Json.Serialization;
using PAO.Lib.Common;

namespace PAO.Lib.Areas.Billing;

/// <summary>The spec's `PaymentSubmissionInput`: a merchant reporting a payment of the due.</summary>
public sealed record PaymentInput
{
    /// <summary>The amount in paisa.</summary>
    public long AmountPaisa { get; init; }
    /// <summary>`cash_to_agent`, `bkash`, `nagad` or `bank`.</summary>
    public string Method { get; init; } = string.Empty;
    /// <summary>The transaction id, receipt number or agent name.</summary>
    public string Reference { get; init; } = string.Empty;
}

/// <summary>The spec's `PaymentRejectInput`.</summary>
public sealed record RejectInput
{
    /// <summary>Why the payment was rejected.</summary>
    public string Reason { get; init; } = string.Empty;
}

/// <summary>The spec's `DueSummary`.</summary>
public sealed record DueSummaryView
{
    /// <summary>The due in paisa.</summary>
    public required long Due { get; init; }
    /// <summary>The block limit in paisa.</summary>
    public required long BlockAmount { get; init; }
    /// <summary>Whether accepting is refused.</summary>
    public required bool Blocked { get; init; }
    /// <summary>The commission rate in basis points.</summary>
    public required int CommissionRateBp { get; init; }
    /// <summary>Paisa reported but not reviewed yet.</summary>
    public required long PendingPayments { get; init; }
}

/// <summary>The spec's `LedgerEntry`.</summary>
public sealed record LedgerEntryView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>`commission` or `payment`.</summary>
    public required string Kind { get; init; }
    /// <summary>The amount in paisa.</summary>
    public required long Amount { get; init; }
    /// <summary>The booking of a commission.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Guid? BookingId { get; init; }
    /// <summary>The booking number of a commission.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? BookingNumber { get; init; }
    /// <summary>The job's final price of a commission.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public long? JobTotal { get; init; }
    /// <summary>The submission of a payment.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Guid? SubmissionId { get; init; }
    /// <summary>When it was booked.</summary>
    public required string CreatedAt { get; init; }
}

/// <summary>The spec's `LedgerEntryList`.</summary>
public sealed record LedgerEntryListView
{
    /// <summary>The rows.</summary>
    public required IReadOnlyList<LedgerEntryView> Items { get; init; }
    /// <summary>The cursor of the next page.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? NextCursor { get; init; }
}

/// <summary>The spec's `PaymentSubmission`.</summary>
public sealed record PaymentSubmissionView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>The merchant.</summary>
    public required Guid ProviderId { get; init; }
    /// <summary>The amount in paisa.</summary>
    public required long Amount { get; init; }
    /// <summary>The method.</summary>
    public required string Method { get; init; }
    /// <summary>The reference.</summary>
    public required string Reference { get; init; }
    /// <summary>`pending`, `confirmed` or `rejected`.</summary>
    public required string Status { get; init; }
    /// <summary>The reviewing admin.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Guid? ReviewerId { get; init; }
    /// <summary>Why it was rejected.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Reason { get; init; }
    /// <summary>When it was submitted.</summary>
    public required string CreatedAt { get; init; }
    /// <summary>When it was reviewed.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? ReviewedAt { get; init; }
    /// <summary>The merchant's name and phone.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public PaymentMerchantView? Merchant { get; init; }
    /// <summary>One share per service the payment settles.</summary>
    public IReadOnlyList<PaymentPartView> Parts { get; init; } = [];
}

/// <summary>The spec's `PaymentMerchant`.</summary>
public sealed record PaymentMerchantView
{
    /// <summary>The name.</summary>
    public required string Name { get; init; }
    /// <summary>The phone.</summary>
    public required string Phone { get; init; }
}

/// <summary>The spec's `PaymentPart`: the share of a payment that settles one service's commissions.</summary>
public sealed record PaymentPartView
{
    /// <summary>The service; the nil id for money that settles no commission.</summary>
    public required Guid ServiceId { get; init; }
    /// <summary>The service's name; "Other" for the nil id.</summary>
    public required Text ServiceName { get; init; }
    /// <summary>The share in paisa.</summary>
    public required long Amount { get; init; }
    /// <summary>`pending`, `confirmed` or `rejected`.</summary>
    public required string Status { get; init; }
    /// <summary>When it was reviewed.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? ReviewedAt { get; init; }
}

/// <summary>The spec's `PaymentSection`: one service's share of the payment list.</summary>
public sealed record PaymentSectionView
{
    /// <summary>The service; the nil id for money that settles no commission.</summary>
    public required Guid ServiceId { get; init; }
    /// <summary>The service's name.</summary>
    public required Text ServiceName { get; init; }
    /// <summary>How many payments have a part here.</summary>
    public required int Payments { get; init; }
    /// <summary>Their parts' total in paisa, rejected parts left out.</summary>
    public required long Amount { get; init; }
    /// <summary>How many parts here wait for a review.</summary>
    public required int Pending { get; init; }
}

/// <summary>The spec's `PaymentSections`.</summary>
public sealed record PaymentSectionsView
{
    /// <summary>The sections, the one with most payments first.</summary>
    public required IReadOnlyList<PaymentSectionView> Items { get; init; }
}

/// <summary>The spec's `PaymentSubmissionList`.</summary>
public sealed record PaymentSubmissionListView
{
    /// <summary>The rows.</summary>
    public required IReadOnlyList<PaymentSubmissionView> Items { get; init; }
    /// <summary>The cursor of the next page.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? NextCursor { get; init; }
}

/// <summary>The spec's `MerchantLedger`.</summary>
public sealed record MerchantLedgerView
{
    /// <summary>The merchant.</summary>
    public required Guid ProviderId { get; init; }
    /// <summary>The due.</summary>
    public required DueSummaryView Summary { get; init; }
    /// <summary>The newest ledger entries.</summary>
    public required LedgerEntryListView Entries { get; init; }
}
