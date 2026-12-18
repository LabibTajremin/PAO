using System.Net;
using System.Text.Json;
using PAO.Lib.Areas.Catalog;
using PAO.Migrator;

namespace PAO.IntegrationTests.Areas;

public sealed class HomeLayoutApiTests(MigratedDatabase database) : IClassFixture<MigratedDatabase>, IAsyncLifetime
{
    private AreaApi api = null!;
    private string customer = string.Empty;
    private string provider = string.Empty;
    private string admin = string.Empty;

    public async ValueTask InitializeAsync()
    {
        var output = new StringWriter();
        Assert.Equal(0, await new[] { "seed" }.RunMigrator(Hosts.Environment(database.Url), Hosts.Paths.Migrations, output,
            () => SeedCommand.Run(Hosts.Paths, Hosts.Environment(database.Url), output)));
        api = await AreaApi.Start(database.Url);
        customer = api.Token("customer");
        provider = api.Token("provider");
        admin = api.Token("catalog_manager");
    }

    public async ValueTask DisposeAsync() => await api.DisposeAsync();

    private static List<string> Keys(JsonElement body, string list) =>
        [.. body.GetProperty(list).EnumerateArray().Select(t => t.GetProperty("key").GetString()!)];

    private static List<string> Sizes(JsonElement body) =>
        [.. body.GetProperty("tiles").EnumerateArray().Select(t => t.GetProperty("size").GetString()!)];

    [Fact]
    public async Task Before_an_edit_home_shows_seven_tiles_by_size_then_follows_the_admin()
    {
        var home = await api.Call(HttpMethod.Get, "/v1/customer/home/layout", customer);
        Assert.Equal(HttpStatusCode.OK, home.Status);
        Assert.Equal(["large", "large", "medium", "medium", "small", "small", "small"], Sizes(home.Body));
        var all = await api.Call(HttpMethod.Get, "/v1/admin/home/layout/customer", admin);
        Assert.True(all.Body.GetProperty("items").GetArrayLength() > 7);
        Assert.All(all.Body.GetProperty("items").EnumerateArray(), i => Assert.True(i.GetProperty("visible").GetBoolean()));
        await Admins_order_hide_and_badge_customer_tiles(Keys(all.Body, "items"));
    }

    private async Task Admins_order_hide_and_badge_customer_tiles(List<string> keys)
    {
        var items = new object[]
        {
            new { key = keys[2], visible = true, badge = new { kind = "promo" }, title = new { en = " Wiring pro ", bn = "ওয়্যারিং" }, subtitle = new { en = "Fans", bn = "ফ্যান" } },
            new { key = keys[0], visible = false },
            new { key = keys[1], visible = true, badge = new { kind = "custom", text = new { en = " Eid ", bn = "ঈদ" } } },
        };
        var saved = await api.Call(HttpMethod.Put, "/v1/admin/home/layout/customer", admin, new { items });
        Assert.Equal(HttpStatusCode.OK, saved.Status);
        var order = Keys(saved.Body, "items");
        Assert.Equal([keys[2], keys[0], keys[1]], order[..3]);
        Assert.All(saved.Body.GetProperty("items").EnumerateArray().Skip(3), i => Assert.False(i.GetProperty("visible").GetBoolean()));

        var home = (await api.Call(HttpMethod.Get, "/v1/customer/home/layout", customer)).Body;
        Assert.Equal([keys[2], keys[1]], Keys(home, "tiles"));
        Assert.Equal("promo", home.GetProperty("tiles")[0].GetProperty("badge").GetProperty("kind").GetString());
        Assert.Equal("Eid", home.GetProperty("tiles")[1].GetProperty("badge").GetProperty("text").GetProperty("en").GetString());
        Assert.False(home.GetProperty("tiles")[0].GetProperty("badge").TryGetProperty("text", out _));
        Assert.Equal("Wiring pro", home.GetProperty("tiles")[0].GetProperty("title").GetProperty("en").GetString());
        Assert.Equal("ফ্যান", home.GetProperty("tiles")[0].GetProperty("subtitle").GetProperty("bn").GetString());
        Assert.False(home.GetProperty("tiles")[1].TryGetProperty("title", out _));
    }

    [Fact]
    public async Task Admins_reorder_partner_tiles_and_new_screens_stay_visible()
    {
        var partner = await api.Call(HttpMethod.Get, "/v1/provider/home/layout", provider);
        Assert.Equal(HomeApps.PartnerTiles, Keys(partner.Body, "tiles"));
        Assert.Equal("Licences", partner.Body.GetProperty("tiles")[2].GetProperty("title").GetProperty("en").GetString());
        Assert.Equal("কাজের সময় ঠিক করুন", partner.Body.GetProperty("tiles")[3].GetProperty("subtitle").GetProperty("bn").GetString());
        var saved = await api.Call(HttpMethod.Put, "/v1/admin/home/layout/partner", admin,
            new { items = new object[] { new { key = "help", visible = true, badge = new { kind = "new" }, size = "small" }, new { key = "jobs", visible = false } } });
        Assert.Equal(HttpStatusCode.OK, saved.Status);
        Assert.Equal("small", saved.Body.GetProperty("items")[0].GetProperty("size").GetString());
        Assert.False(saved.Body.GetProperty("items")[1].TryGetProperty("size", out _));
        var home = (await api.Call(HttpMethod.Get, "/v1/provider/home/layout", provider)).Body;
        Assert.Equal(["help", "earnings", "documents", "schedule", "ratings", "training"], Keys(home, "tiles"));
        // A pinned size wins over the place; the others keep the size their place gives.
        Assert.Equal(["small", "large", "medium", "medium", "small", "small"], Sizes(home));
    }

    [Fact]
    public async Task Bad_layouts_and_callers_are_refused()
    {
        var cases = new (string App, object Body, HttpStatusCode Status)[]
        {
            ("partner", new { items = new object[] { new { key = "wallet", visible = true } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true }, new { key = "help", visible = false } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, badge = new { kind = "custom" } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, badge = new { kind = "promo", text = new { en = "a", bn = "b" } } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, badge = new { kind = "custom", text = new { en = " ", bn = "b" } } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, badge = new { kind = "custom", text = new { en = new string('a', 25), bn = "b" } } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, title = new { en = new string('a', 41), bn = "b" } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, subtitle = new { en = "a", bn = " " } } } }, HttpStatusCode.UnprocessableEntity),
            ("partner", new { items = new object[] { new { key = "help", visible = true, size = "huge" } } }, HttpStatusCode.UnprocessableEntity),
            ("customer", new { items = new object[] { new { key = Guid.NewGuid().ToString(), visible = true } } }, HttpStatusCode.UnprocessableEntity),
            ("shop", new { items = Array.Empty<object>() }, HttpStatusCode.UnprocessableEntity),
        };
        foreach (var (app, body, status) in cases)
        {
            Assert.Equal(status, (await api.Call(HttpMethod.Put, $"/v1/admin/home/layout/{app}", admin, body)).Status);
        }
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, "/v1/admin/home/layout/partner", customer)).Status);
    }
}
