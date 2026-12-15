using PAO.Core.Areas.Billing.Repositories;
using PAO.Core.Areas.Catalog.Services.Shared;
using PAO.Core.Areas.Merchant.Services.Shared;
using PAO.EF.Billing;
using PAO.Lib.Areas.Billing;
using PAO.Lib.Areas.Merchant;
using PAO.Lib.Common;
using PAO.Lib.Mapping;

namespace PAO.Core.Areas.Billing.Services;

/// <summary>Payments as the apps show them: with the merchant, and one tagged part per service.</summary>
public sealed class PaymentDetails(PaymentPartsRepository parts, ICatalogSharedService catalog, IMerchantSharedService merchants, IMapper mapper)
{
    /// <summary>The name of money that settles no service's commission.</summary>
    public static readonly Text Other = new() { En = "Other", Bn = "অন্যান্য" };

    // Enough for every merchant a phone fragment can match in practice; the list is for finding one.
    private const int MerchantMatches = 50;

    /// <summary>The views of `rows`, in their order.</summary>
    public async Task<IReadOnlyList<PaymentSubmissionView>> Views(IReadOnlyList<PaymentSubmissionRecord> rows, CancellationToken cancellationToken)
    {
        if (rows.Count == 0)
        {
            return [];
        }
        var names = await Names(cancellationToken);
        var shares = (await parts.Parts([.. rows.Select(r => r.Id)], cancellationToken)).ToLookup(p => p.SubmissionId);
        var people = await merchants.GetMerchants([.. rows.Select(r => r.ProviderId).Distinct()], cancellationToken);
        return [.. rows.Select(r => mapper.Map<PaymentSubmissionRecord, PaymentSubmissionView>(r) with
        {
            Merchant = people.TryGetValue(r.ProviderId, out var m) ? new PaymentMerchantView { Name = m.FullName, Phone = m.Phone } : null,
            Parts = [.. shares[r.Id].OrderByDescending(p => p.AmountPaisa).ThenBy(p => p.ServiceId).Select(p => Part(p, names))],
        })];
    }

    /// <summary>The view of one payment.</summary>
    public async Task<PaymentSubmissionView> View(PaymentSubmissionRecord row, CancellationToken cancellationToken) =>
        (await Views([row], cancellationToken))[0];

    /// <summary>Every service's name by id.</summary>
    public async Task<IReadOnlyDictionary<Guid, Text>> Names(CancellationToken cancellationToken) =>
        (await catalog.ListServices(cancellationToken)).ToDictionary(s => s.Id, s => s.Name);

    /// <summary>The name of `serviceId`, <see cref="Other"/> for the nil id or a service no longer listed.</summary>
    public static Text Name(IReadOnlyDictionary<Guid, Text> names, Guid serviceId) => names.GetValueOrDefault(serviceId) ?? Other;

    /// <summary>The merchants whose phone contains the digits of `phone`; null when no phone is given.</summary>
    public async Task<IReadOnlyList<Guid>?> MerchantsByPhone(string? phone, CancellationToken cancellationToken)
    {
        var digits = new string((phone ?? string.Empty).Where(char.IsAsciiDigit).ToArray());
        if (digits.Length == 0)
        {
            return null;
        }
        var found = await merchants.SearchMerchants(new MerchantQuery { Text = digits, Status = string.Empty, Limit = MerchantMatches }, cancellationToken);
        return [.. found.Select(m => m.Id)];
    }

    private static PaymentPartView Part(PaymentPartRecord p, IReadOnlyDictionary<Guid, Text> names) => new()
    {
        ServiceId = p.ServiceId,
        ServiceName = Name(names, p.ServiceId),
        Amount = p.AmountPaisa,
        Status = p.Status,
        ReviewedAt = p.ReviewedAt is { } at ? IsoTime.Format(at) : null,
    };
}
