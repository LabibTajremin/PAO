using System.Net;
using System.Text.Json;
using PAO.Lib.Areas.Catalog;
using PAO.TestKit;

namespace PAO.IntegrationTests.Areas;

/// <summary>Caterer setup, menu photos with their review, and caterer search (M38, M39, A14, C72, C73; ADR-0051).</summary>
public sealed class CateringApiTests : IAsyncLifetime
{
    private static readonly Guid Catering = SeedIds.For("service", "home-catering");
    private const string Setup = "/v1/provider/catering";
    private const string Photos = "/v1/provider/catering/photos";
    private const string Review = "/v1/admin/menu-photos";
    private PeopleApi api = null!;
    private string url = string.Empty;
    private BookingWorld w = null!;
    private string admin = string.Empty;

    public async ValueTask InitializeAsync()
    {
        api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());
        var caterer = await BookingWorld.VerifiedProvider(api, "01712345621", Catering);
        var (customer, address) = await BookingWorld.NewCustomer(api, "01812345622");
        w = BookingWorld.For(api, caterer, customer, address);
        admin = api.Api.Token("super_admin");
    }

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private static string? Code((HttpStatusCode, JsonElement Body) r) => PeopleApi.Code(r.Body);

    private static object Body(bool office = true, bool party = false, int[]? days = null, int radius = 6) =>
        new { office, party, days = days ?? [0, 1, 2, 3, 4], radiusKm = radius, minBoxes = 10, minGuests = 25 };

    private async Task<JsonElement> Find(string query) =>
        (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/caterers?serviceId={Catering}&{query}")).Body;

    [Fact]
    public async Task A_caterer_sets_up_the_service_and_customers_find_it_by_type_day_and_radius()
    {
        var start = (await w.AsProvider(HttpMethod.Get, Setup)).Body;
        Assert.Equal((false, 5), (start.GetProperty("saved").GetBoolean(), start.GetProperty("radiusKm").GetInt32()));
        Assert.Empty((await Find($"addressId={w.AddressId}&type=office")).GetProperty("items").EnumerateArray());
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, Setup, Body(office: false))));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, Setup, Body(days: [1, 1]))));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, Setup, Body(radius: 16))));
        var saved = (await w.AsProvider(HttpMethod.Put, Setup, Body(days: [4, 0, 1]))).Body;
        Assert.Equal((true, "0,1,4"), (saved.GetProperty("saved").GetBoolean(), string.Join(',', saved.GetProperty("days").EnumerateArray().Select(d => d.GetInt32()))));

        var card = Assert.Single((await Find($"addressId={w.AddressId}&type=office&day=1")).GetProperty("items").EnumerateArray());
        Assert.Equal((w.Provider.Id, 6), (card.GetProperty("id").GetGuid(), card.GetProperty("radiusKm").GetInt32()));
        Assert.Empty((await Find($"addressId={w.AddressId}&type=party")).GetProperty("items").EnumerateArray());
        Assert.Empty((await Find($"addressId={w.AddressId}&type=office&day=5")).GetProperty("items").EnumerateArray());
        Assert.Single((await Find("lat=23.8207&lng=90.4066&type=office")).GetProperty("items").EnumerateArray());
        await w.AsProvider(HttpMethod.Put, Setup, Body(radius: 1));
        Assert.Empty((await Find("lat=23.8207&lng=90.4066&type=office")).GetProperty("items").EnumerateArray());

        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/caterers?serviceId={Catering}&addressId={w.AddressId}")).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/caterers?serviceId={Catering}&type=office")).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/caterers?serviceId={Catering}&addressId={w.AddressId}&type=office&day=9")).Status);
        Assert.Equal(HttpStatusCode.NotFound, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/caterers/{Guid.NewGuid()}?serviceId={Catering}&addressId={w.AddressId}")).Status);
    }

    [Fact]
    public async Task Menu_photos_reach_customers_only_once_approved()
    {
        await w.AsProvider(HttpMethod.Put, Setup, Body(party: true));
        var avatar = await api.Avatar(w.Provider.Token, "provider");
        Assert.Equal("UPLOAD_INVALID", Code(await w.AsProvider(HttpMethod.Post, Photos, new { mediaIds = new[] { avatar } })));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Post, Photos, new { mediaIds = Array.Empty<Guid>() })));
        var first = await api.Avatar(w.Provider.Token, "provider", "menu_photo");
        var second = await api.Avatar(w.Provider.Token, "provider", "menu_photo");
        var added = await w.AsProvider(HttpMethod.Post, Photos, new { mediaIds = new[] { first, second } });
        Assert.Equal(HttpStatusCode.Created, added.Status);
        Assert.All(added.Body.GetProperty("items").EnumerateArray(), p => Assert.Equal("pending", p.GetProperty("status").GetString()));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Post, Photos, new { mediaIds = Enumerable.Range(0, 11).Select(_ => Guid.NewGuid()).ToArray() })));

        var detail = $"/v1/customer/caterers/{w.Provider.Id}?serviceId={Catering}&addressId={w.AddressId}";
        Assert.Equal(0, (await w.AsCustomer(HttpMethod.Get, detail)).Body.GetProperty("photoUrls").GetArrayLength());
        var queue = (await api.Call(HttpMethod.Get, Review, admin)).Body.GetProperty("items").EnumerateArray().ToList();
        Assert.Equal(2, queue.Count);
        Assert.Equal(w.Provider.Id, queue[0].GetProperty("providerId").GetGuid());
        var (a, b) = (queue[0].GetProperty("id").GetGuid(), queue[1].GetProperty("id").GetGuid());
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, $"{Review}/{a}/reject", admin, new { reason = " " })).Status);
        var rejected = (await api.Call(HttpMethod.Post, $"{Review}/{a}/reject", admin, new { reason = "Blurry" })).Body;
        Assert.Equal(("rejected", "Blurry"), (rejected.GetProperty("status").GetString(), rejected.GetProperty("rejectionReason").GetString()));
        Assert.Equal("approved", (await api.Call(HttpMethod.Post, $"{Review}/{b}/approve", admin)).Body.GetProperty("status").GetString());
        Assert.Equal("ALREADY_DECIDED", Code(await api.Call(HttpMethod.Post, $"{Review}/{b}/approve", admin)));
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Post, $"{Review}/{Guid.NewGuid()}/approve", admin)).Status);
        Assert.Single((await api.Call(HttpMethod.Get, $"{Review}?status=approved", admin)).Body.GetProperty("items").EnumerateArray());
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Get, $"{Review}?status=maybe", admin)).Status);
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, Review, w.Provider.Token)).Status);

        var shown = (await w.AsCustomer(HttpMethod.Get, detail)).Body;
        Assert.Equal((1, 10, 25), (shown.GetProperty("photoUrls").GetArrayLength(), shown.GetProperty("minBoxes").GetInt32(), shown.GetProperty("minGuests").GetInt32()));
        var card = Assert.Single((await Find($"addressId={w.AddressId}&type=party")).GetProperty("items").EnumerateArray());
        Assert.False(string.IsNullOrEmpty(card.GetProperty("photoUrl").GetString()));
        var mine = (await w.AsProvider(HttpMethod.Get, Photos)).Body.GetProperty("items").EnumerateArray().Select(p => p.GetProperty("status").GetString());
        Assert.Equal(["rejected", "approved"], mine);

        Assert.Equal(HttpStatusCode.NotFound, (await w.AsProvider(HttpMethod.Delete, $"{Photos}/{Guid.NewGuid()}")).Status);
        Assert.Single((await w.AsProvider(HttpMethod.Delete, $"{Photos}/{a}")).Body.GetProperty("items").EnumerateArray());
    }
}
