using System.Text.Json.Serialization;
using PAO.Lib.Common;

namespace PAO.Lib.Areas.Verification;

/// <summary>Where a partner's licence for a service stands (ADR-0050).</summary>
public static class LicenceStatus
{
    /// <summary>None was added.</summary>
    public const string Missing = "missing";
    /// <summary>Waiting for an admin.</summary>
    public const string Pending = "pending";
    /// <summary>An admin matched it with the photos.</summary>
    public const string Approved = "approved";
    /// <summary>An admin turned it down; the partner adds it again.</summary>
    public const string Rejected = "rejected";
}

/// <summary>The body of saveLicence (M09b).</summary>
public sealed record LicenceInput
{
    /// <summary>The number as printed; needed when the licence type asks for it.</summary>
    public string? Number { get; init; }
    /// <summary>The last day it is valid; needed when the licence type asks for it.</summary>
    public DateOnly? ExpiresOn { get; init; }
    /// <summary>One to five uploaded `licence` photos.</summary>
    public required IReadOnlyList<Guid> MediaIds { get; init; }
}

/// <summary>One service of the partner that asks for a licence, and the licence if any.</summary>
public sealed record LicenceView
{
    /// <summary>The service.</summary>
    public required Guid ServiceId { get; init; }
    /// <summary>The service name.</summary>
    public required Text ServiceName { get; init; }
    /// <summary>`optional` or `required`.</summary>
    public required string Requirement { get; init; }
    /// <summary>The licence asked for.</summary>
    public required Text LicenceName { get; init; }
    /// <summary>Whether the partner types the licence number.</summary>
    public required bool AsksNumber { get; init; }
    /// <summary>Whether the partner types the last valid day.</summary>
    public required bool AsksExpiry { get; init; }
    /// <summary>`missing`, `pending`, `approved` or `rejected`.</summary>
    public required string Status { get; init; }
    /// <summary>Whether the date passed, or a required licence is missing.</summary>
    public required bool Expired { get; init; }
    /// <summary>The typed number.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Number { get; init; }
    /// <summary>The typed last valid day.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DateOnly? ExpiresOn { get; init; }
    /// <summary>The photos; admins open them with getDocumentViewUrl.</summary>
    public required IReadOnlyList<Guid> MediaIds { get; init; }
    /// <summary>Why an admin rejected it.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? RejectionReason { get; init; }
}

/// <summary>A partner's licences, one per service that asks for one.</summary>
public sealed record LicenceListView
{
    /// <summary>The licences, by service name.</summary>
    public required IReadOnlyList<LicenceView> Items { get; init; }
}
