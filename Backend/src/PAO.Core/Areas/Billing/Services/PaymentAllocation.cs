namespace PAO.Core.Areas.Billing.Services;

/// <summary>One service's share of a payment.</summary>
public sealed record PaymentShare(Guid ServiceId, long AmountPaisa);

/// <summary>A commission still on the ledger: its service (none for old rows) and amount.</summary>
public sealed record OwedCommission(Guid? ServiceId, long AmountPaisa);

/// <summary>
/// Splits a payment by service (owner, 2026-12-15). Money settles the oldest commissions
/// first, so the payments already made cover the head of the list and a new one takes the
/// commissions after them; what is left over settles nothing yet and goes to
/// <see cref="Unassigned"/>.
/// </summary>
public static class PaymentAllocation
{
    /// <summary>The service id of money that settles no commission.</summary>
    public static readonly Guid Unassigned = Guid.Empty;

    /// <summary>
    /// The shares of `amountPaisa` over `commissions` (oldest first) once `coveredPaisa` of them
    /// is paid by earlier payments; services in the order they are first reached.
    /// </summary>
    public static IReadOnlyList<PaymentShare> Split(IReadOnlyList<OwedCommission> commissions, long coveredPaisa, long amountPaisa)
    {
        var shares = new List<PaymentShare>();
        var skip = coveredPaisa;
        var left = amountPaisa;
        foreach (var c in commissions)
        {
            var paidBefore = Math.Min(skip, c.AmountPaisa);
            skip -= paidBefore;
            var take = Math.Min(c.AmountPaisa - paidBefore, left);
            if (take > 0)
            {
                Add(shares, c.ServiceId ?? Unassigned, take);
                left -= take;
            }
        }
        if (left > 0)
        {
            Add(shares, Unassigned, left);
        }
        return shares;
    }

    private static void Add(List<PaymentShare> shares, Guid service, long amount)
    {
        var i = shares.FindIndex(s => s.ServiceId == service);
        if (i < 0)
        {
            shares.Add(new PaymentShare(service, amount));
            return;
        }
        shares[i] = shares[i] with { AmountPaisa = shares[i].AmountPaisa + amount };
    }
}
