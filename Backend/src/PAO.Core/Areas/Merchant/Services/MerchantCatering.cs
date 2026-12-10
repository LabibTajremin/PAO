using PAO.Core.Areas.Merchant.Repositories;
using PAO.EF.Merchant;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Merchant.Services;

/// <summary>Caterer setups and menu photos with their review (M38, M39, A14; ADR-0051).</summary>
public sealed class MerchantCatering(CateringRepository repository, MerchantRepository merchants, MerchantPeers peers, IClock clock, IIdGenerator ids)
{
    private const int MaxPhotos = 12;

    /// <summary>What a partner who never saved a setup starts from: every day but Friday.</summary>
    public static readonly CatererSetupView Defaults = new()
    {
        Saved = false,
        Office = true,
        Party = false,
        Days = [0, 1, 2, 3, 4, 6],
        RadiusKm = 5,
        MinBoxes = 10,
        MinGuests = 25,
    };

    /// <summary>The partner's setup, or the defaults.</summary>
    public async Task<CatererSetupView> Setup(Guid providerId, CancellationToken cancellationToken) =>
        (await Setups([providerId], cancellationToken)).GetValueOrDefault(providerId, Defaults);

    /// <summary>The saved setups of `providerIds`.</summary>
    public async Task<IReadOnlyDictionary<Guid, CatererSetupView>> Setups(IReadOnlyCollection<Guid> providerIds, CancellationToken cancellationToken) =>
        (await repository.Profiles(providerIds, cancellationToken)).ToDictionary(c => c.ProviderId, View);

    /// <summary>Saves what, when and how far the partner caters.</summary>
    public async Task<CatererSetupView> Save(Guid providerId, CatererSetupInput input, CancellationToken cancellationToken)
    {
        var days = input.Days.Distinct().Order().ToList();
        var bad = !(input.Office || input.Party) || days.Count == 0 || days.Count != input.Days.Count || days.Exists(d => d is < 0 or > 6)
            || input.RadiusKm is < 1 or > 15 || input.MinBoxes is < 1 or > 1000 || input.MinGuests is < 1 or > 2000;
        if (bad)
        {
            throw new DomainException(MerchantReasons.Invalid);
        }
        await merchants.Get(providerId, cancellationToken);
        await repository.SaveProfile(new CatererProfileRecord
        {
            ProviderId = providerId,
            Office = input.Office,
            Party = input.Party,
            Days = [.. days.Select(d => (short)d)],
            RadiusKm = input.RadiusKm,
            MinBoxes = input.MinBoxes,
            MinGuests = input.MinGuests,
        }, cancellationToken);
        return await Setup(providerId, cancellationToken);
    }

    /// <summary>The partner's photos with their review state.</summary>
    public async Task<MenuPhotoListView> Photos(Guid providerId, CancellationToken cancellationToken) =>
        new() { Items = await Views(providerId, await repository.Photos([providerId], null, cancellationToken), null, cancellationToken) };

    /// <summary>Adds photos; each waits for review, and a partner keeps at most twelve.</summary>
    public async Task<MenuPhotoListView> Add(Guid providerId, MenuPhotosInput input, CancellationToken cancellationToken)
    {
        var have = (await repository.Photos([providerId], null, cancellationToken)).Count;
        var media = input.MediaIds;
        if (media.Count == 0 || media.Distinct().Count() != media.Count || have + media.Count > MaxPhotos)
        {
            throw new DomainException(MerchantReasons.Invalid);
        }
        foreach (var id in media)
        {
            await peers.AttachMenuPhoto(providerId, id, cancellationToken);
            await repository.AddPhoto(new MenuPhotoRecord
            {
                Id = ids.NewId(),
                ProviderId = providerId,
                MediaId = id,
                Status = MenuPhotoStatus.Pending,
                CreatedAt = clock.Now,
            }, cancellationToken);
        }
        return await Photos(providerId, cancellationToken);
    }

    /// <summary>Removes one of the partner's photos and its file.</summary>
    public async Task<MenuPhotoListView> Remove(Guid providerId, Guid photoId, CancellationToken cancellationToken)
    {
        var photo = await repository.Photo(photoId, cancellationToken);
        if (photo is null || photo.ProviderId != providerId)
        {
            throw new DomainException(MerchantErrors.NotFound);
        }
        await repository.RemovePhoto(photoId, cancellationToken);
        await peers.DeleteMedia(photo.MediaId, cancellationToken);
        return await Photos(providerId, cancellationToken);
    }

    /// <summary>Photos in a review state across caterers, with the caterer's name, oldest first.</summary>
    public async Task<MenuPhotoListView> Review(Guid adminId, string status, CancellationToken cancellationToken)
    {
        var rows = await repository.InState(status, cancellationToken);
        var names = (await merchants.GetMany([.. rows.Select(r => r.ProviderId).Distinct()], cancellationToken)).ToDictionary(m => m.Id, m => m.FullName);
        return new() { Items = await Views(adminId, rows, names, cancellationToken) };
    }

    /// <summary>Approves or rejects a pending photo; `provider.not_pending` when it was decided.</summary>
    public async Task<MenuPhotoView> Decide(Guid adminId, Guid photoId, bool approve, string? reason, CancellationToken cancellationToken)
    {
        if (!approve && string.IsNullOrWhiteSpace(reason))
        {
            throw new DomainException(MerchantReasons.Invalid);
        }
        var photo = await repository.Photo(photoId, cancellationToken) ?? throw new DomainException(MerchantErrors.NotFound);
        if (!await repository.Decide(photoId, approve, approve ? null : reason!.Trim(), cancellationToken))
        {
            throw new DomainException(MerchantReasons.NotPending);
        }
        var name = (await merchants.Get(photo.ProviderId, cancellationToken)).FullName;
        var decided = (await repository.Photo(photoId, cancellationToken))!;
        return (await Views(adminId, [decided], new Dictionary<Guid, string> { [photo.ProviderId] = name }, cancellationToken))[0];
    }

    /// <summary>The approved photos of each caterer in `providerIds`, oldest first.</summary>
    public async Task<IReadOnlyDictionary<Guid, IReadOnlyList<Guid>>> Approved(IReadOnlyCollection<Guid> providerIds, CancellationToken cancellationToken) =>
        (await repository.Photos(providerIds, MenuPhotoStatus.Approved, cancellationToken))
            .GroupBy(p => p.ProviderId).ToDictionary(g => g.Key, g => (IReadOnlyList<Guid>)[.. g.Select(p => p.MediaId)]);

    private async Task<List<MenuPhotoView>> Views(Guid viewer, List<MenuPhotoRecord> rows, Dictionary<Guid, string>? names, CancellationToken cancellationToken)
    {
        var views = new List<MenuPhotoView>(rows.Count);
        foreach (var p in rows)
        {
            views.Add(new MenuPhotoView
            {
                Id = p.Id,
                Status = p.Status,
                RejectionReason = p.RejectionReason,
                CreatedAt = p.CreatedAt,
                ProviderId = names is null ? null : p.ProviderId,
                ProviderName = names?.GetValueOrDefault(p.ProviderId),
                Url = await peers.PhotoUrl(viewer, p.MediaId, cancellationToken),
            });
        }
        return views;
    }

    private static CatererSetupView View(CatererProfileRecord c) => new()
    {
        Saved = true,
        Office = c.Office,
        Party = c.Party,
        Days = [.. c.Days.Select(d => (int)d)],
        RadiusKm = c.RadiusKm,
        MinBoxes = c.MinBoxes,
        MinGuests = c.MinGuests,
    };
}
