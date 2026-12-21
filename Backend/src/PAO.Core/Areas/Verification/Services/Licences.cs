using PAO.Core.Areas.Verification.Repositories;
using PAO.EF.Verification;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Areas.Media;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Verification.Services;

/// <summary>Partners' licences per service (P31, ADR-0050).</summary>
public sealed class Licences(LicenceRepository repository, VerificationPeers peers, IClock clock)
{
    /// <summary>Today in Dhaka, the calendar licence dates are in.</summary>
    public DateOnly Today => DhakaDates.Today(clock.Now);

    /// <summary>One entry per service of the partner that asks for a licence, by service name.</summary>
    public async Task<LicenceListView> List(Guid providerId, CancellationToken cancellationToken)
    {
        var merchant = await peers.Merchant(providerId, cancellationToken);
        var held = (await repository.Of(providerId, cancellationToken)).ToDictionary(l => l.ServiceId);
        var types = await peers.LicenceTypes(cancellationToken);
        var items = (await peers.Services(cancellationToken))
            .Where(s => merchant.ServiceIds.Contains(s.Id) && s.LicenceRequirement != LicenceRequirements.Off && s.LicenceTypeId is not null)
            .OrderBy(s => s.Name.En, StringComparer.Ordinal)
            .Select(s => View(s, types[s.LicenceTypeId!.Value], held.GetValueOrDefault(s.Id)));
        return new LicenceListView { Items = [.. items] };
    }

    /// <summary>Saves the partner's licence for a service that asks for one; it waits for review.</summary>
    public async Task<LicenceListView> Save(Guid providerId, Guid serviceId, LicenceInput input, CancellationToken cancellationToken)
    {
        if (input.MediaIds.Count is 0 or > 5 || input.MediaIds.Distinct().Count() != input.MediaIds.Count)
        {
            throw new DomainException(VerificationReasons.Invalid);
        }
        var merchant = await peers.Merchant(providerId, cancellationToken);
        var service = (await peers.Service(serviceId, cancellationToken)).Service;
        if (!merchant.ServiceIds.Contains(serviceId) || service.LicenceRequirement == LicenceRequirements.Off || service.LicenceTypeId is not { } type)
        {
            throw new DomainException(VerificationReasons.Invalid);
        }
        var asks = (await peers.LicenceTypes(cancellationToken))[type];
        var number = asks.AsksNumber ? input.Number?.Trim() : null;
        var expiresOn = asks.AsksExpiry ? input.ExpiresOn : null;
        // A detail the type does not ask for is dropped, one it asks for must be valid.
        if ((asks.AsksNumber && number is not { Length: > 0 and <= 40 }) || (asks.AsksExpiry && (expiresOn is null || expiresOn < Today)))
        {
            throw new DomainException(VerificationReasons.Invalid);
        }
        foreach (var media in input.MediaIds)
        {
            await peers.Attach(providerId, media, [MediaPurpose.Licence], cancellationToken);
        }
        await repository.Save(new LicenceRecord
        {
            ProviderId = providerId,
            ServiceId = serviceId,
            LicenceTypeId = type,
            Number = number,
            ExpiresOn = expiresOn,
            MediaIds = [.. input.MediaIds],
            Status = LicenceStatus.Pending,
        }, cancellationToken);
        return await List(providerId, cancellationToken);
    }

    /// <summary>Approves or rejects a pending licence; `verification.not_pending` when none waits.</summary>
    public async Task<LicenceListView> Decide(Guid providerId, Guid serviceId, bool approve, string? reason, CancellationToken cancellationToken)
    {
        if (!approve && string.IsNullOrWhiteSpace(reason))
        {
            throw new DomainException(VerificationReasons.Invalid);
        }
        await peers.Merchant(providerId, cancellationToken);
        if (!await repository.Decide(providerId, serviceId, approve, approve ? null : reason!.Trim(), cancellationToken))
        {
            throw new DomainException(VerificationReasons.NotPending);
        }
        return await List(providerId, cancellationToken);
    }

    /// <summary>
    /// The partners among `providerIds` without a valid licence for the service: one that has
    /// expired, or none at all where the service requires one. They still get jobs (item 14).
    /// </summary>
    public async Task<IReadOnlySet<Guid>> Lapsed(Guid serviceId, string requirement, IReadOnlyCollection<Guid> providerIds, CancellationToken cancellationToken)
    {
        if (requirement == LicenceRequirements.Off || providerIds.Count == 0)
        {
            return new HashSet<Guid>();
        }
        var expiry = await repository.ExpiryFor(serviceId, providerIds, cancellationToken);
        var dated = await AsksExpiry(serviceId, cancellationToken);
        var today = Today;
        return providerIds.Where(p => expiry.TryGetValue(p, out var on) ? dated && on < today : requirement == LicenceRequirements.Required).ToHashSet();
    }

    // A type can stop asking for an end date after partners gave one; such a date no longer counts.
    private async Task<bool> AsksExpiry(Guid serviceId, CancellationToken cancellationToken)
    {
        var type = (await peers.Service(serviceId, cancellationToken)).Service.LicenceTypeId;
        return type is not { } id || (await peers.LicenceTypes(cancellationToken))[id].AsksExpiry;
    }

    private LicenceView View(CatalogService s, LicenceTypeView type, LicenceRecord? l) => new()
    {
        ServiceId = s.Id,
        ServiceName = s.Name,
        Requirement = s.LicenceRequirement,
        LicenceName = type.Name,
        AsksNumber = type.AsksNumber,
        AsksExpiry = type.AsksExpiry,
        Status = l?.Status ?? LicenceStatus.Missing,
        Expired = l is null ? s.LicenceRequirement == LicenceRequirements.Required : type.AsksExpiry && l.ExpiresOn < Today,
        Number = l?.Number,
        ExpiresOn = l?.ExpiresOn,
        MediaIds = l?.MediaIds ?? [],
        RejectionReason = l?.RejectionReason,
    };
}
