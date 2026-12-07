using PAO.Core.Areas.Verification.Services;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Verification.Features.Licences;

/// <summary>A partner's licences, one per service that asks for one (M31, A13).</summary>
public sealed record ListLicences(Guid ProviderId) : IQuery<LicenceListView>;

/// <summary>Saves the partner's licence for a service (M09b).</summary>
public sealed record SaveLicence(Guid ProviderId, Guid ServiceId, LicenceInput Input) : ICommand<LicenceListView>;

/// <summary>An admin approves or rejects a pending licence after matching the typed values with the photos (A13).</summary>
public sealed record DecideLicence(Guid ProviderId, Guid ServiceId, bool Approve, string? Reason) : ICommand<LicenceListView>;

/// <summary>Answers <see cref="ListLicences"/>.</summary>
public sealed class ListLicencesHandler(Services.Licences licences) : IRequestHandler<ListLicences, LicenceListView>
{
    /// <inheritdoc />
    public Task<LicenceListView> Handle(ListLicences request, CancellationToken cancellationToken) =>
        licences.List(request.ProviderId, cancellationToken);
}

/// <summary>Answers <see cref="SaveLicence"/>.</summary>
public sealed class SaveLicenceHandler(Services.Licences licences) : IRequestHandler<SaveLicence, LicenceListView>
{
    /// <inheritdoc />
    public Task<LicenceListView> Handle(SaveLicence request, CancellationToken cancellationToken) =>
        licences.Save(request.ProviderId, request.ServiceId, request.Input, cancellationToken);
}

/// <summary>Answers <see cref="DecideLicence"/>.</summary>
public sealed class DecideLicenceHandler(Services.Licences licences) : IRequestHandler<DecideLicence, LicenceListView>
{
    /// <inheritdoc />
    public Task<LicenceListView> Handle(DecideLicence request, CancellationToken cancellationToken) =>
        licences.Decide(request.ProviderId, request.ServiceId, request.Approve, request.Reason, cancellationToken);
}

/// <summary>Answers <see cref="RemindLicences"/>.</summary>
public sealed class RemindLicencesHandler(LicenceReminders reminders) : IRequestHandler<RemindLicences, int>
{
    /// <inheritdoc />
    public Task<int> Handle(RemindLicences request, CancellationToken cancellationToken) => reminders.Remind(cancellationToken);
}
