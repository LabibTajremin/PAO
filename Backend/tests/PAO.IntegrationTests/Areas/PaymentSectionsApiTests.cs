using System.Net;
using System.Text.Json;
using PAO.Lib.Areas.Catalog;
using PAO.TestKit;
using static PAO.IntegrationTests.Areas.BookingWorld;

namespace PAO.IntegrationTests.Areas;

/// <summary>
/// The admin's payment sections (owner, 2026-12-15; ADR-0055): a payment is split over the
/// services whose commissions it settles, and each section confirms its own part.
/// </summary>
public sealed class PaymentSectionsApiTests : IAsyncLifetime
{
    private const string Admin = "/v1/admin/billing/payments";
    private const string Mine = "/v1/provider/billing/payments";
    private static readonly Guid Plumber = SeedIds.For("service", "plumber");
    private PeopleApi api = null!;
    private string url = string.Empty;
    private string admin = string.Empty;

    public async ValueTask InitializeAsync()
    {
        api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());
        admin = api.Api.Token(Guid.NewGuid(), "super_admin");
    }

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private Task<(HttpStatusCode Status, JsonElement Body)> AsAdmin(string path, HttpMethod? method = null) =>
        api.Call(method ?? HttpMethod.Get, path, admin);

    private static string Id(JsonElement e) => e.GetProperty("id").GetString()!;

    private static string[] Parts(JsonElement payment) =>
        [.. payment.GetProperty("parts").EnumerateArray().Select(p =>
            $"{p.GetProperty("serviceName").GetProperty("en").GetString()} {p.GetProperty("amount").GetInt64()} {p.GetProperty("status").GetString()}")];

    private static string[] Sections(JsonElement body) =>
        [.. body.GetProperty("items").EnumerateArray().Select(s =>
            $"{s.GetProperty("serviceName").GetProperty("en").GetString()} {s.GetProperty("payments").GetInt32()} " +
            $"{s.GetProperty("amount").GetInt64()} {s.GetProperty("pending").GetInt32()}")];

    // ৳100 of electrician commission from a real job, then ৳50 for a plumbing job.
    private async Task<BookingWorld> Owing()
    {
        var w = await Create(api);
        await w.Completed("sec-1");
        await w.Relay();
        api.Clock.Advance(TimeSpan.FromMinutes(1));
        await api.Deliver("booking.BookingCompleted",
            new { bookingId = Guid.NewGuid(), providerId = w.Provider.Id, serviceId = Plumber, number = "PAO-9", totalPaisa = 50_000 }, api.Bus(true));
        return w;
    }

    [Fact]
    public async Task Splits_each_payment_over_the_oldest_commissions_by_service_and_finds_it_by_phone_year_and_section()
    {
        var w = await Owing();
        var first = (await w.AsProvider(HttpMethod.Post, Mine, new { amountPaisa = 12_000, method = "bkash", reference = "TX-1" })).Body;
        Assert.Equal(["Electrician 10000 pending", "Plumber 2000 pending"], Parts(first));
        api.Clock.Advance(TimeSpan.FromMinutes(1));
        var second = (await w.AsProvider(HttpMethod.Post, Mine, new { amountPaisa = 5_000, method = "nagad", reference = "TX-2" })).Body;
        Assert.Equal(["Plumber 3000 pending", "Other 2000 pending"], Parts(second));
        var found = (await AsAdmin($"{Admin}?phone=0171-2345601")).Body.GetProperty("items");
        Assert.Equal([Id(second), Id(first)], found.EnumerateArray().Select(Id));
        Assert.Equal("+8801712345601", found[0].GetProperty("merchant").GetProperty("phone").GetString());
        Assert.False(string.IsNullOrEmpty(found[0].GetProperty("merchant").GetProperty("name").GetString()));
        Assert.Equal(["Plumber 2 5000 2", "Electrician 1 10000 1", "Other 1 2000 1"], Sections((await AsAdmin($"{Admin}/sections?phone=345601")).Body));
        var electrical = (await AsAdmin($"{Admin}?serviceId={Electrician}")).Body.GetProperty("items");
        Assert.Equal([Id(first)], electrical.EnumerateArray().Select(Id));
        var year = api.Clock.Now.ToOffset(TimeSpan.FromHours(6)).Year;
        Assert.Equal(2, (await AsAdmin($"{Admin}?year={year}")).Body.GetProperty("items").GetArrayLength());
        Assert.Equal(0, (await AsAdmin($"{Admin}?year={year - 1}")).Body.GetProperty("items").GetArrayLength());
        Assert.Equal(0, (await AsAdmin($"{Admin}?phone=01999999999")).Body.GetProperty("items").GetArrayLength());
        Assert.Empty(Sections((await AsAdmin($"{Admin}/sections?phone=01999999999")).Body));
        Assert.Equal(["Plumber 2 5000 2", "Electrician 1 10000 1", "Other 1 2000 1"], Sections((await AsAdmin($"{Admin}/sections?year={year}")).Body));
        Assert.Equal("VALIDATION_FAILED", PeopleApi.Code((await AsAdmin($"{Admin}?year=1999")).Body));
        Assert.Equal("VALIDATION_FAILED", PeopleApi.Code((await AsAdmin($"{Admin}/sections?phone={new string('1', 21)}")).Body));
        Assert.Equal(Parts(second), Parts((await w.AsProvider(HttpMethod.Get, $"{Mine}?limit=1")).Body.GetProperty("items")[0]));
    }

    [Fact]
    public async Task Confirms_each_section_s_part_on_its_own_and_the_last_part_credits_the_whole_payment()
    {
        var w = await Owing();
        var first = Id((await w.AsProvider(HttpMethod.Post, Mine, new { amountPaisa = 12_000, method = "bkash", reference = "TX-1" })).Body);
        var part = $"{Admin}/{first}/parts";
        var one = (await AsAdmin($"{part}/{Electrician}/confirm", HttpMethod.Post)).Body;
        Assert.Equal("pending", one.GetProperty("status").GetString());
        Assert.Equal(["Electrician 10000 confirmed", "Plumber 2000 pending"], Parts(one));
        Assert.Equal(15_000L, (await w.AsProvider(HttpMethod.Get, "/v1/provider/billing/summary")).Body.GetProperty("due").GetInt64());
        Assert.Equal("PAYMENT_NOT_PENDING", PeopleApi.Code((await AsAdmin($"{part}/{Electrician}/confirm", HttpMethod.Post)).Body));
        Assert.Equal(HttpStatusCode.NotFound, (await AsAdmin($"{part}/{Guid.NewGuid()}/confirm", HttpMethod.Post)).Status);
        Assert.Equal(1, (await AsAdmin($"{Admin}?serviceId={Plumber}&status=pending")).Body.GetProperty("items").GetArrayLength());
        Assert.Equal(0, (await AsAdmin($"{Admin}?serviceId={Electrician}&status=pending")).Body.GetProperty("items").GetArrayLength());
        var all = (await AsAdmin($"{part}/{Plumber}/confirm", HttpMethod.Post)).Body;
        Assert.Equal("confirmed", all.GetProperty("status").GetString());
        Assert.Equal(["Electrician 10000 confirmed", "Plumber 2000 confirmed"], Parts(all));
        Assert.Equal(3_000L, (await w.AsProvider(HttpMethod.Get, "/v1/provider/billing/summary")).Body.GetProperty("due").GetInt64());
        var second = Id((await w.AsProvider(HttpMethod.Post, Mine, new { amountPaisa = 3_000, method = "nagad", reference = "TX-2" })).Body);
        var rejected = (await api.Call(HttpMethod.Post, $"{Admin}/{second}/reject", admin, new { reason = "No such transaction" })).Body;
        Assert.Equal(["Plumber 3000 rejected"], Parts(rejected));
        var third = Id((await w.AsProvider(HttpMethod.Post, Mine, new { amountPaisa = 3_000, method = "nagad", reference = "TX-3" })).Body);
        Assert.Equal(["Plumber 3000 confirmed"], Parts((await AsAdmin($"{Admin}/{third}/confirm", HttpMethod.Post)).Body));
        Assert.Equal(["Plumber 3 5000 0", "Electrician 1 10000 0"], Sections((await AsAdmin($"{Admin}/sections")).Body));
    }
}
