using PAO.Core.Areas.Catalog.Repositories;
using PAO.Core.Areas.Catalog.Services;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Features.HomeLayout.Commands;

/// <summary>Replaces an app's home layout with the admin's order, switches and badges (A15, A15b).</summary>
public sealed record SaveHomeLayout(string App, HomeLayoutInput Input) : ICommand<HomeLayoutInput>;

/// <summary>Checks the keys against what the app can show, then stores the list.</summary>
public sealed class SaveHomeLayoutHandler(HomeLayoutRepository repository, HomeLayoutService layouts)
    : IRequestHandler<SaveHomeLayout, HomeLayoutInput>
{
    /// <inheritdoc />
    public async Task<HomeLayoutInput> Handle(SaveHomeLayout request, CancellationToken cancellationToken)
    {
        var keys = await layouts.Keys(request.App, cancellationToken);
        CatalogChanges.Check(HomeLayoutRules.IsValid(request.Input, keys), CatalogReasons.Invalid);
        await repository.Replace(request.App, HomeLayoutRules.Rows(request.App, request.Input), cancellationToken);
        return new() { Items = await layouts.Items(request.App, cancellationToken) };
    }
}
