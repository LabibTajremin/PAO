using PAO.Core.Areas.Catalog.Repositories;
using PAO.Lib.Areas.Catalog;

namespace PAO.Core.Areas.Catalog.Services;

/// <summary>The tiles an app's home can show and how the admin arranged them (ADR-0046).</summary>
public sealed class HomeLayoutService(HomeLayoutRepository repository, CatalogTreeService tree)
{
    /// <summary>The keys `app` can place: published services in catalog order, or the partner screens.</summary>
    public async Task<IReadOnlyList<string>> Keys(string app, CancellationToken cancellationToken) =>
        app == HomeApps.Partner
            ? HomeApps.PartnerTiles
            : [.. CatalogRules.ServicesOf((await tree.Published(cancellationToken)).Categories).Select(s => s.Id.ToString())];

    /// <summary>Every tile of `app` in order, stored edits merged with the current keys.</summary>
    public async Task<IReadOnlyList<HomeLayoutItem>> Items(string app, CancellationToken cancellationToken) =>
        HomeLayoutRules.Merge(await repository.List(app, cancellationToken), await Keys(app, cancellationToken),
            newVisible: app == HomeApps.Partner);
}
