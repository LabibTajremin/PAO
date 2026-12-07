using PAO.Core.Areas.Catalog.Services;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Features.HomeLayout.Queries;

/// <summary>The home an app draws (C07, M15): at most seven sized tiles.</summary>
public sealed record GetHomeLayout(string App) : IQuery<HomeLayoutView>;

/// <summary>Every tile of an app's home in order, hidden ones too (A15, A15b).</summary>
public sealed record GetAdminHomeLayout(string App) : IQuery<HomeLayoutInput>;

/// <summary>Answers <see cref="GetHomeLayout"/>.</summary>
public sealed class GetHomeLayoutHandler(HomeLayoutService layouts) : IRequestHandler<GetHomeLayout, HomeLayoutView>
{
    /// <inheritdoc />
    public async Task<HomeLayoutView> Handle(GetHomeLayout request, CancellationToken cancellationToken) =>
        HomeLayoutRules.Public(await layouts.Items(request.App, cancellationToken));
}

/// <summary>Answers <see cref="GetAdminHomeLayout"/>.</summary>
public sealed class GetAdminHomeLayoutHandler(HomeLayoutService layouts) : IRequestHandler<GetAdminHomeLayout, HomeLayoutInput>
{
    /// <inheritdoc />
    public async Task<HomeLayoutInput> Handle(GetAdminHomeLayout request, CancellationToken cancellationToken) =>
        new() { Items = await layouts.Items(request.App, cancellationToken) };
}
