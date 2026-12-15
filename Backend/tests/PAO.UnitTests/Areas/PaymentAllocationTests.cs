using PAO.Core.Areas.Billing.Services;

namespace PAO.UnitTests.Areas;

public sealed class PaymentAllocationTests
{
    private static readonly Guid Electric = Guid.NewGuid();
    private static readonly Guid Plumbing = Guid.NewGuid();

    private static readonly OwedCommission[] Owed =
    [
        new(Electric, 1000), new(Plumbing, 500), new(Electric, 300), new(null, 200),
    ];

    private static string Split(long covered, long amount) =>
        string.Join(", ", PaymentAllocation.Split(Owed, covered, amount).Select(s =>
            $"{(s.ServiceId == Electric ? "E" : s.ServiceId == Plumbing ? "P" : "-")}{s.AmountPaisa}"));

    [Theory]
    [InlineData(0L, 800L, "E800")]
    [InlineData(0L, 1800L, "E1300, P500")]
    [InlineData(800L, 400L, "E200, P200")]
    [InlineData(1500L, 600L, "E300, -300")]
    [InlineData(2000L, 50L, "-50")]
    [InlineData(5000L, 700L, "-700")]
    public void Takes_the_oldest_unpaid_commissions_first_merging_by_service(long covered, long amount, string expected)
    {
        Assert.Equal(expected, Split(covered, amount));
    }

    [Fact]
    public void A_payment_with_nothing_owed_settles_no_service()
    {
        Assert.Equal([new PaymentShare(PaymentAllocation.Unassigned, 900)], PaymentAllocation.Split([], 0, 900));
    }
}
