using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using PAO.EF;
using PAO.Lib.Areas.Catalog;
using PAO.TestKit;

namespace PAO.IntegrationTests.Areas;

/// <summary>Bazar list orders: the list, the receipt, the total and the commission (C71; ADR-0051).</summary>
public sealed class BazarApiTests : IAsyncLifetime
{
    private static readonly Guid Bazar = SeedIds.For("service", "bazar-shopping");
    private static readonly Guid Fee = SeedIds.For("sub-service", "shopper-fee");
    private PeopleApi api = null!;
    private string url = string.Empty;
    private BookingWorld w = null!;

    public async ValueTask InitializeAsync()
    {
        api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());
        var shopper = await BookingWorld.VerifiedProvider(api, "01712345611", Bazar);
        var (customer, address) = await BookingWorld.NewCustomer(api, "01812345612");
        w = BookingWorld.For(api, shopper, customer, address);
    }

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private static string? Code((HttpStatusCode, JsonElement Body) r) => PeopleApi.Code(r.Body);

    private object Booking() =>
        new { providerId = w.Provider.Id, serviceId = Bazar, timing = "asap", addressId = w.AddressId, items = new[] { new { subServiceId = Fee, quantity = 1 } } };

    private object Order(object list) => new { booking = Booking(), list };

    // Without a photo the field is left out, as the apps send it; the contract has no null.
    private static Dictionary<string, object> List(long budget, Guid? photo = null, int count = 2)
    {
        var list = new Dictionary<string, object>
        {
            ["items"] = Enumerable.Range(0, count).Select(i => new { name = i == 0 ? " Rui fish " : "Potato", quantity = i == 0 ? "1 kg" : "2 kg" }).ToArray(),
            ["budgetPaisa"] = budget,
        };
        if (photo is { } id)
        {
            list["listMediaId"] = id;
        }
        return list;
    }

    private Task<(HttpStatusCode Status, JsonElement Body)> Place(string key, object list) =>
        w.Send(HttpMethod.Post, "/v1/customer/bazar-orders", w.Customer.Token, Order(list), key);

    private async Task<long> Scalar(string sql)
    {
        using var scope = api.Services.CreateScope();
        return (await scope.ServiceProvider.GetRequiredService<PaoDbContext>().Database.SqlQueryRaw<long>(sql).ToListAsync())[0];
    }

    [Fact]
    public async Task A_shopper_buys_the_list_within_the_budget_and_the_fee_alone_earns_commission()
    {
        Assert.Equal("PROVIDER_UNAVAILABLE", Code(await w.Send(HttpMethod.Post, "/v1/customer/bookings", w.Customer.Token, Booking(), "plain-booking")));
        Assert.Equal("VALIDATION_FAILED", Code(await Place("bad-budget", List(5_000))));
        Assert.Equal("VALIDATION_FAILED", Code(await Place("bad-items", List(200_000, count: 0))));
        var avatar = await api.Avatar(w.Customer.Token, "customer");
        Assert.Equal("VALIDATION_FAILED", Code(await Place("bad-photo", List(200_000, avatar))));
        var photo = await api.Avatar(w.Customer.Token, "customer", "bazar_list");
        var placed = await Place("bazar-order", List(200_000, photo));
        Assert.Equal(HttpStatusCode.Created, placed.Status);
        var id = Guid.Parse(placed.Body.GetProperty("id").GetString()!);
        Assert.Equal(id, Guid.Parse((await Place("bazar-order", List(200_000, photo))).Body.GetProperty("id").GetString()!));
        var mine = (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{id}/shopping-list")).Body;
        Assert.Equal(("Rui fish", 200_000L, 0), (mine.GetProperty("items")[0].GetProperty("name").GetString(), mine.GetProperty("budgetPaisa").GetInt64(), mine.GetProperty("receiptPhotoUrls").GetArrayLength()));
        Assert.False(string.IsNullOrEmpty(mine.GetProperty("listPhotoUrl").GetString()));
        Assert.Equal(2, (await w.AsProvider(HttpMethod.Get, $"/v1/provider/jobs/{id}/shopping-list")).Body.GetProperty("items").GetArrayLength());

        var receipt = await api.Avatar(w.Provider.Token, "provider", "receipt");
        object Receipt(long amount, params Guid[] media) => new { amountPaisa = amount, mediaIds = media };
        var path = $"/v1/provider/jobs/{id}/shopping-receipt";
        Assert.Equal("BOOKING_INVALID_TRANSITION", Code(await w.AsProvider(HttpMethod.Put, path, Receipt(150_000, receipt))));
        await w.Run(id);
        Assert.Equal("RECEIPT_REQUIRED", Code(await w.Job(id, "complete", new { cashReceived = true })));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, path, Receipt(150_000))));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, path, Receipt(250_000, receipt))));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, path, Receipt(150_000, avatar))));
        var saved = (await w.AsProvider(HttpMethod.Put, path, Receipt(150_000, receipt))).Body;
        Assert.Equal((150_000L, 1), (saved.GetProperty("receiptPaisa").GetInt64(), saved.GetProperty("receiptPhotoUrls").GetArrayLength()));
        var booking = (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{id}")).Body;
        Assert.Equal(165_000L, booking.GetProperty("total").GetInt64());
        Assert.Equal(HttpStatusCode.OK, (await w.Job(id, "complete", new { cashReceived = true })).Status);
        await w.Relay();
        Assert.Equal(15_000L, await Scalar($"SELECT job_total_paisa AS \"Value\" FROM billing.ledger_entries WHERE booking_id = '{id}'"));
    }

    [Fact]
    public async Task Only_a_party_to_a_Bazar_order_reads_its_list()
    {
        var id = Guid.Parse((await Place("bazar-order", List(200_000))).Body.GetProperty("id").GetString()!);
        var (stranger, _) = await BookingWorld.NewCustomer(api, "01812345613");
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Get, $"/v1/customer/bookings/{id}/shopping-list", stranger.Token)).Status);
        Assert.Equal(HttpStatusCode.NotFound, (await w.AsProvider(HttpMethod.Get, $"/v1/provider/jobs/{Guid.NewGuid()}/shopping-list")).Status);
        var list = (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{id}/shopping-list")).Body;
        Assert.True(!list.TryGetProperty("listPhotoUrl", out var photo) || photo.ValueKind == JsonValueKind.Null);
    }
}
