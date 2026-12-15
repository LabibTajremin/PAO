using PAO.Core.Areas.Catalog.Repositories;
using PAO.Core.Areas.Catalog.Services;
using PAO.Core.Areas.Catalog.Services.Icons;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Common;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Features.Seed.Commands;

/// <summary>
/// Loads the reference catalog idempotently, every item published in file order, with ids derived
/// from the seed keys and each item's painting from `PaintingFolder` stored as its icon (ADR-0056).
/// A row an admin edited since the last seed, and a price an admin set, are left alone. With
/// `OnlyWhenChanged` it does nothing when the files' `Fingerprint` matches the last seed's.
/// </summary>
public sealed record SeedCatalog(
    IReadOnlyList<SeedCategory> Categories,
    string? PaintingFolder = null,
    string Fingerprint = "",
    bool OnlyWhenChanged = false) : ICommand<bool>;

/// <summary>Writes the seed catalog in one transaction; true when it ran.</summary>
public sealed class SeedCatalogHandler(
    CatalogWriteRepository writer, CatalogChanges changes, SeedPaintings paintings, IIdGenerator ids, IClock clock)
    : IRequestHandler<SeedCatalog, bool>
{
    private static readonly Text NoText = new() { En = string.Empty, Bn = string.Empty };

    /// <inheritdoc />
    public async Task<bool> Handle(SeedCatalog request, CancellationToken cancellationToken)
    {
        var state = await writer.SeedState(cancellationToken);
        if (request.OnlyWhenChanged && state?.Fingerprint == request.Fingerprint)
        {
            return false;
        }
        var run = new SeedRun(state?.SeededAt, await IconUrls(request, cancellationToken));
        await changes.Record(
            async w =>
            {
                foreach (var (c, order) in request.Categories.Select((c, i) => (c, i)))
                {
                    var id = SeedIds.For("category", c.Key);
                    var category = new CategoryNode
                    {
                        Id = id,
                        Name = c.Name,
                        IconKey = c.Icon,
                        IconUrl = run.UrlOf(c.Icon),
                        SortOrder = order,
                        Published = true,
                    };
                    await w.SaveCategory(category, cancellationToken, run.SeededAt);
                    foreach (var (s, sortOrder) in c.Services.Select((s, i) => (s, i)))
                    {
                        await SeedService(w, run, id, s, sortOrder, cancellationToken);
                    }
                }
                await w.SaveSeedState(request.Fingerprint, cancellationToken);
            },
            cancellationToken);
        return true;
    }

    private async Task<IReadOnlyDictionary<string, string>> IconUrls(SeedCatalog request, CancellationToken cancellationToken)
    {
        if (request.PaintingFolder is null)
        {
            return new Dictionary<string, string>();
        }
        var keys = request.Categories.SelectMany(c => c.Services.SelectMany(s => s.SubServices.Select(x => x.Icon).Append(s.Icon)).Append(c.Icon));
        return await paintings.Upload(request.PaintingFolder, keys.OfType<string>(), cancellationToken);
    }

    private async Task SeedService(
        CatalogWriteRepository w, SeedRun run, Guid categoryId, SeedService s, int sortOrder, CancellationToken cancellationToken)
    {
        var service = new ServiceNode
        {
            Id = SeedIds.For("service", s.Key),
            CategoryId = categoryId,
            Name = s.Name,
            IconKey = s.Icon,
            IconUrl = run.UrlOf(s.Icon),
            Model = s.Model,
            RequiredLevel = s.RequiredLevel,
            SearchRadiusM = s.SearchRadiusM,
            WomenProvidersOnly = s.WomenProvidersOnly,
            RequiresLevel2 = s.RequiresLevel2,
            Level2Checklist = s.Level2Checklist,
            Schedule = s.Schedule,
            SortOrder = sortOrder,
            Published = true,
        };
        CatalogChanges.Check(CatalogRules.IsValidService(service), CatalogReasons.Invalid);
        await w.SaveService(service, cancellationToken, run.SeededAt);
        foreach (var (sub, order) in s.SubServices.Select((x, i) => (x, i)))
        {
            await SeedSubService(w, run, service.Id, sub, order, cancellationToken);
        }
    }

    private async Task SeedSubService(
        CatalogWriteRepository w, SeedRun run, Guid serviceId, SeedSubService sub, int sortOrder, CancellationToken cancellationToken)
    {
        var id = SeedIds.For("sub-service", sub.Key);
        await w.SaveSubService(new SubServiceNode
        {
            Id = id,
            ServiceId = serviceId,
            Name = sub.Name,
            Description = NoText,
            Inclusions = [],
            Exclusions = [],
            Unit = sub.Unit,
            MaxQuantity = sub.MaxQuantity,
            IconKey = sub.Icon,
            IconUrl = run.UrlOf(sub.Icon),
            SortOrder = sortOrder,
            Published = true,
        }, cancellationToken, run.SeededAt);
        // A version is added only when the price differs, so reseeding the same file adds none.
        await w.AddSeedPrice(new PriceVersionInfo
        {
            Id = ids.NewId(),
            SubServiceId = id,
            Amount = sub.PricePaisa,
            EffectiveFrom = clock.Now,
            CreatedBy = Guid.Empty,
        }, cancellationToken);
    }

    private sealed record SeedRun(DateTimeOffset? SeededAt, IReadOnlyDictionary<string, string> IconUrls)
    {
        public string? UrlOf(string? key) => key is not null && IconUrls.TryGetValue(key, out var url) ? url : null;
    }
}
