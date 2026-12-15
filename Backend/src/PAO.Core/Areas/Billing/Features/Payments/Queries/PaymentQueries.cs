using FluentValidation;
using PAO.Core.Areas.Billing.Repositories;
using PAO.Core.Areas.Billing.Services;
using PAO.Lib.Areas.Billing;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Billing.Features.Payments.Queries;

/// <summary>
/// Payment submissions, newest first: one merchant's (partner app), or the admin's list narrowed
/// by status, a merchant's phone, a year in Dhaka time and a service's section (owner, 2026-12-15).
/// </summary>
public sealed record ListPayments(Guid? ProviderId, string? Status, string? Cursor, int? Limit) : IQuery<PaymentSubmissionListView>
{
    /// <summary>Digits of the merchant's phone; any merchant whose phone contains them.</summary>
    public string? Phone { get; init; }

    /// <summary>The calendar year the payment was sent in.</summary>
    public int? Year { get; init; }

    /// <summary>Only payments with a part for this service; the status is then that part's.</summary>
    public Guid? ServiceId { get; init; }
}

/// <summary>The admin's payment sections: one per service the matching payments cover.</summary>
public sealed record GetPaymentSections(string? Phone, int? Year) : IQuery<PaymentSectionsView>;

/// <summary>Checks <see cref="ListPayments"/>.</summary>
public sealed class ListPaymentsValidator : AbstractValidator<ListPayments>
{
    private static readonly HashSet<string?> Statuses = [null, BillingKinds.Pending, BillingKinds.Confirmed, BillingKinds.Rejected];

    /// <summary>A known status or none, and a sane phone and year.</summary>
    public ListPaymentsValidator()
    {
        RuleFor(r => r.Status).Must(Statuses.Contains);
        RuleFor(r => r.Phone).MaximumLength(PaymentSearch.PhoneLength);
        RuleFor(r => r.Year).InclusiveBetween(PaymentSearch.FirstYear, PaymentSearch.LastYear);
    }
}

/// <summary>Checks <see cref="GetPaymentSections"/>.</summary>
public sealed class GetPaymentSectionsValidator : AbstractValidator<GetPaymentSections>
{
    /// <summary>A sane phone and year.</summary>
    public GetPaymentSectionsValidator()
    {
        RuleFor(r => r.Phone).MaximumLength(PaymentSearch.PhoneLength);
        RuleFor(r => r.Year).InclusiveBetween(PaymentSearch.FirstYear, PaymentSearch.LastYear);
    }
}

/// <summary>Answers <see cref="ListPayments"/>.</summary>
public sealed class ListPaymentsHandler(BillingAccounts accounts, PaymentDetails details) : IRequestHandler<ListPayments, PaymentSubmissionListView>
{
    /// <inheritdoc />
    public async Task<PaymentSubmissionListView> Handle(ListPayments request, CancellationToken cancellationToken)
    {
        var who = request.ProviderId is { } me ? [me] : await details.MerchantsByPhone(request.Phone, cancellationToken);
        if (who is { Count: 0 })
        {
            return new PaymentSubmissionListView { Items = [] };
        }
        var filter = new PaymentFilter(who, request.Year, request.ServiceId, request.Status);
        var page = await accounts.Submissions(filter, request.Cursor, request.Limit, cancellationToken);
        return new PaymentSubmissionListView { Items = await details.Views(page.Items, cancellationToken), NextCursor = page.NextCursor };
    }
}

/// <summary>Answers <see cref="GetPaymentSections"/>; the busiest section first.</summary>
public sealed class GetPaymentSectionsHandler(PaymentPartsRepository parts, PaymentDetails details)
    : IRequestHandler<GetPaymentSections, PaymentSectionsView>
{
    /// <inheritdoc />
    public async Task<PaymentSectionsView> Handle(GetPaymentSections request, CancellationToken cancellationToken)
    {
        var who = await details.MerchantsByPhone(request.Phone, cancellationToken);
        if (who is { Count: 0 })
        {
            return new PaymentSectionsView { Items = [] };
        }
        var rows = await parts.Sections(new PaymentFilter(who, request.Year, null, null), cancellationToken);
        var names = await details.Names(cancellationToken);
        return new PaymentSectionsView
        {
            Items = [.. rows.OrderByDescending(r => r.Payments).ThenByDescending(r => r.AmountPaisa).ThenBy(r => r.ServiceId).Select(r => new PaymentSectionView
            {
                ServiceId = r.ServiceId,
                ServiceName = PaymentDetails.Name(names, r.ServiceId),
                Payments = r.Payments,
                Amount = r.AmountPaisa,
                Pending = r.Pending,
            })],
        };
    }
}

/// <summary>Bounds of the admin's payment search.</summary>
public static class PaymentSearch
{
    /// <summary>Longest phone text accepted.</summary>
    public const int PhoneLength = 20;

    /// <summary>First year a payment can fall in.</summary>
    public const int FirstYear = 2020;

    /// <summary>Last year a payment can fall in.</summary>
    public const int LastYear = 2100;
}
