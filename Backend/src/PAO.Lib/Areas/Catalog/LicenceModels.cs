using System.Text.Json.Serialization;
using PAO.EF.Catalog;
using PAO.Lib.Common;
using PAO.Lib.Mapping;

namespace PAO.Lib.Areas.Catalog;

/// <summary>Whether a service asks its partners for a licence (ADR-0050).</summary>
public static class LicenceRequirements
{
    /// <summary>No licence is asked for.</summary>
    public const string Off = "off";
    /// <summary>A partner may add one.</summary>
    public const string Optional = "optional";
    /// <summary>A partner must add one.</summary>
    public const string Required = "required";

    /// <summary>Every value.</summary>
    public static readonly IReadOnlyList<string> All = [Off, Optional, Required];
}

/// <summary>The body of createLicenceType and updateLicenceType.</summary>
public sealed record LicenceTypeInput
{
    /// <summary>The name, e.g. "Driving licence".</summary>
    public required Text Name { get; init; }
    /// <summary>Whether services may ask for it; true when absent.</summary>
    public bool? Active { get; init; }
    /// <summary>Who issues it, e.g. "BRTA"; absent when unknown.</summary>
    public Text? IssuedBy { get; init; }
    /// <summary>Whether partners type its number; true when absent.</summary>
    public bool? AsksNumber { get; init; }
    /// <summary>Whether partners type its last valid day; true when absent.</summary>
    public bool? AsksExpiry { get; init; }
}

/// <summary>A service that asks for a licence type.</summary>
public sealed record LicenceTypeUse
{
    /// <summary>The service.</summary>
    public required Guid ServiceId { get; init; }
    /// <summary>The service name.</summary>
    public required Text Name { get; init; }
    /// <summary>`optional` or `required`.</summary>
    public required string Requirement { get; init; }
}

/// <summary>A licence type (A12 in Figma).</summary>
public sealed record LicenceTypeView
{
    /// <summary>The id.</summary>
    public required Guid Id { get; init; }
    /// <summary>The name.</summary>
    public required Text Name { get; init; }
    /// <summary>Whether services may ask for it.</summary>
    public required bool Active { get; init; }
    /// <summary>Who issues it; null when unknown.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Text? IssuedBy { get; init; }
    /// <summary>Whether partners type its number.</summary>
    public required bool AsksNumber { get; init; }
    /// <summary>Whether partners type its last valid day.</summary>
    public required bool AsksExpiry { get; init; }
    /// <summary>The services that ask for it, by English name.</summary>
    public IReadOnlyList<LicenceTypeUse> UsedBy { get; init; } = [];
}

/// <summary>The licence types, by English name.</summary>
public sealed record LicenceTypeListView
{
    /// <summary>The types.</summary>
    public required IReadOnlyList<LicenceTypeView> Items { get; init; }
}

/// <summary>Licence type maps.</summary>
public sealed class LicenceMappingProfile : IMappingProfile
{
    /// <inheritdoc />
    public void Configure(MappingRegistry registry) => registry
        .Add<LicenceTypeRecord, LicenceTypeView>((t, _) => new LicenceTypeView
        {
            Id = t.Id,
            Name = new Text { En = t.NameEn, Bn = t.NameBn },
            Active = t.Active,
            IssuedBy = t.IssuedByEn is null ? null : new Text { En = t.IssuedByEn, Bn = t.IssuedByBn! },
            AsksNumber = t.AsksNumber,
            AsksExpiry = t.AsksExpiry,
        });
}
