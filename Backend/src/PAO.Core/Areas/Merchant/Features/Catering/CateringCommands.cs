using PAO.Core.Areas.Merchant.Services;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Merchant.Features.Catering;

/// <summary>The partner's caterer setup (M38).</summary>
public sealed record GetCatererSetup(Guid ProviderId) : IQuery<CatererSetupView>;

/// <summary>Saves the partner's caterer setup (M38).</summary>
public sealed record SaveCatererSetup(Guid ProviderId, CatererSetupInput Input) : ICommand<CatererSetupView>;

/// <summary>The partner's menu photos (M39).</summary>
public sealed record ListMenuPhotos(Guid ProviderId) : IQuery<MenuPhotoListView>;

/// <summary>Adds menu photos waiting for review (M39).</summary>
public sealed record AddMenuPhotos(Guid ProviderId, MenuPhotosInput Input) : ICommand<MenuPhotoListView>;

/// <summary>Removes a menu photo (M39).</summary>
public sealed record RemoveMenuPhoto(Guid ProviderId, Guid PhotoId) : ICommand<MenuPhotoListView>;

/// <summary>Menu photos in a review state (A14).</summary>
public sealed record ReviewMenuPhotos(Guid AdminId, string Status) : IQuery<MenuPhotoListView>;

/// <summary>An admin approves or rejects a pending menu photo (A14).</summary>
public sealed record DecideMenuPhoto(Guid AdminId, Guid PhotoId, bool Approve, string? Reason) : ICommand<MenuPhotoView>;

/// <summary>Answers the catering requests.</summary>
public sealed class CateringHandlers(MerchantCatering catering) :
    IRequestHandler<GetCatererSetup, CatererSetupView>,
    IRequestHandler<SaveCatererSetup, CatererSetupView>,
    IRequestHandler<ListMenuPhotos, MenuPhotoListView>,
    IRequestHandler<AddMenuPhotos, MenuPhotoListView>,
    IRequestHandler<RemoveMenuPhoto, MenuPhotoListView>,
    IRequestHandler<ReviewMenuPhotos, MenuPhotoListView>,
    IRequestHandler<DecideMenuPhoto, MenuPhotoView>
{
    /// <inheritdoc />
    public Task<CatererSetupView> Handle(GetCatererSetup request, CancellationToken cancellationToken) => catering.Setup(request.ProviderId, cancellationToken);

    /// <inheritdoc />
    public Task<CatererSetupView> Handle(SaveCatererSetup request, CancellationToken cancellationToken) =>
        catering.Save(request.ProviderId, request.Input, cancellationToken);

    /// <inheritdoc />
    public Task<MenuPhotoListView> Handle(ListMenuPhotos request, CancellationToken cancellationToken) => catering.Photos(request.ProviderId, cancellationToken);

    /// <inheritdoc />
    public Task<MenuPhotoListView> Handle(AddMenuPhotos request, CancellationToken cancellationToken) =>
        catering.Add(request.ProviderId, request.Input, cancellationToken);

    /// <inheritdoc />
    public Task<MenuPhotoListView> Handle(RemoveMenuPhoto request, CancellationToken cancellationToken) =>
        catering.Remove(request.ProviderId, request.PhotoId, cancellationToken);

    /// <inheritdoc />
    public Task<MenuPhotoListView> Handle(ReviewMenuPhotos request, CancellationToken cancellationToken) =>
        catering.Review(request.AdminId, request.Status, cancellationToken);

    /// <inheritdoc />
    public Task<MenuPhotoView> Handle(DecideMenuPhoto request, CancellationToken cancellationToken) =>
        catering.Decide(request.AdminId, request.PhotoId, request.Approve, request.Reason, cancellationToken);
}
