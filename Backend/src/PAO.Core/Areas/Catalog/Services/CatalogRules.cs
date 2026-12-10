using PAO.Lib.Areas.Catalog;
using PAO.Lib.Common;

namespace PAO.Core.Areas.Catalog.Services;

/// <summary>The catalog rules (PRD §4): names, icons, models, levels, radius, units and prices.</summary>
public static class CatalogRules
{
    /// <summary>The service models, in PRD order.</summary>
    public static readonly IReadOnlyList<string> Models = [ServiceModel.OnDemand, ServiceModel.DurationHire, ServiceModel.Listing, ServiceModel.PartnerReferral, ServiceModel.ScheduledDelivery, ServiceModel.ShoppingList];

    /// <summary>What one quantity of a sub-service can mean.</summary>
    public static readonly IReadOnlyList<string> Units = [PriceUnit.Job, PriceUnit.Unit, PriceUnit.Hour, PriceUnit.Day];

    /// <summary>Reports whether a category has both names and an icon.</summary>
    public static bool IsValidCategory(Text name, string iconKey) => ValidName(name) && Filled(iconKey);

    /// <summary>Reports whether a service keeps the catalog rules.</summary>
    public static bool IsValidService(ServiceNode s)
    {
        var wellFormed = ValidName(s.Name) && Filled(s.IconKey) && Models.Contains(s.Model)
            && s.RequiredLevel is >= 0 and <= 2 && s.SearchRadiusM is >= 500 and <= 50_000;
        // A service that needs Level 2 before the first booking requires level 2 (D7).
        // Only a scheduled-delivery service has, and must have, valid ordering rules (ADR-0041).
        var scheduled = s.Model == ServiceModel.ScheduledDelivery ? s.Schedule?.IsValid == true : s.Schedule is null;
        // A licence rule other than off names the licence it asks for (ADR-0050).
        var licence = s.LicenceRequirement == LicenceRequirements.Off || (LicenceRequirements.All.Contains(s.LicenceRequirement) && s.LicenceTypeId is not null);
        return wellFormed && scheduled && licence && (!s.RequiresLevel2 || s.RequiredLevel >= 2);
    }

    /// <summary>Reports whether a sub-service has names, a known unit and a positive maximum.</summary>
    public static bool IsValidSubService(Text name, string unit, int maxQuantity) =>
        ValidName(name) && Units.Contains(unit) && maxQuantity >= 1;

    /// <summary>
    /// Reports whether an icon key is absent or names a library painting: lowercase words joined
    /// by hyphens, as the apps' asset names are (ADR-0052).
    /// </summary>
    public static bool IsIconKeyOrAbsent(string? key) =>
        key is null || (key.Length is >= 1 and <= 40 && key.All(c => c is (>= 'a' and <= 'z') or (>= '0' and <= '9') or '-'));

    /// <summary>Reports whether an amount in paisa can be a price.</summary>
    public static bool IsValidPrice(long amount) => amount >= 0;

    /// <summary>Reports whether a banner has both titles, a full subtitle if any and an https image URL if any.</summary>
    public static bool IsValidBanner(BannerInput b) =>
        ValidName(b.Title) && (b.Subtitle is null || ValidName(b.Subtitle))
        && (b.ImageUrl is null || (b.ImageUrl.Length <= 500 && Uri.TryCreate(b.ImageUrl, UriKind.Absolute, out var url) && url.Scheme == Uri.UriSchemeHttps));

    /// <summary>Keeps only published categories, services and sub-services.</summary>
    public static IReadOnlyList<CategoryNode> PublishedOnly(IEnumerable<CategoryNode> tree) =>
        [.. tree.Where(c => c.Published).Select(c => c with
        {
            Services = [.. c.Services.Where(s => s.Published).Select(s => s with { SubServices = [.. s.SubServices.Where(ss => ss.Published)] })],
        })];

    /// <summary>Every service of a tree, in tree order.</summary>
    public static IReadOnlyList<ServiceNode> ServicesOf(IEnumerable<CategoryNode> tree) => [.. tree.SelectMany(c => c.Services)];

    private static bool Filled(string s) => !string.IsNullOrWhiteSpace(s);

    /// <summary>Reports whether both names have text.</summary>
    public static bool ValidName(Text n) => Filled(n.En) && Filled(n.Bn);
}
