using System.Net;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using PAO.BackgroundJobs;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;
using PAO.TestKit;
using static PAO.IntegrationTests.Areas.BookingWorld;

namespace PAO.IntegrationTests.Areas;

/// <summary>Licences per service: types, the rule on a service, the partner's licence, review, the card flag and reminders (ADR-0050).</summary>
public sealed class LicenceApiTests : IAsyncLifetime
{
    private const string Types = "/v1/admin/catalog/licence-types";
    private const string Mine = "/v1/provider/licences";
    private PeopleApi api = null!;
    private string url = string.Empty;
    private BookingWorld w = null!;
    private string catalog = string.Empty;
    private string reviewer = string.Empty;

    public async ValueTask InitializeAsync()
    {
        api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());
        w = await Create(api);
        catalog = api.Api.Token("catalog_manager");
        reviewer = api.Api.Token("super_admin");
    }

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private static string? Code((HttpStatusCode, JsonElement Body) r) => PeopleApi.Code(r.Body);

    private string Today(int days) => DhakaDates.Today(api.Clock.Now).AddDays(days).ToString("yyyy-MM-dd");

    private async Task<bool> CardSaysExpired()
    {
        var near = await w.AsCustomer(HttpMethod.Get, $"/v1/customer/providers/nearby?serviceId={Electrician}&subServiceId={Fan}&quantity=1&addressId={w.AddressId}");
        var card = near.Body.GetProperty("items").EnumerateArray().Single(c => c.GetProperty("id").GetGuid() == w.Provider.Id);
        return card.TryGetProperty("licenceExpired", out var flag) && flag.GetBoolean();
    }

    /// <summary>Sets the electrician's licence rule through the admin API, keeping the rest of the service.</summary>
    private async Task<(HttpStatusCode Status, JsonElement Body)> Rule(string requirement, Guid? type)
    {
        var tree = await api.Call(HttpMethod.Get, "/v1/admin/catalog", catalog);
        var s = tree.Body.GetProperty("categories").EnumerateArray().SelectMany(c => c.GetProperty("services").EnumerateArray())
            .Single(x => x.GetProperty("id").GetGuid() == Electrician);
        return await api.Call(HttpMethod.Put, $"/v1/admin/catalog/services/{Electrician}", catalog, new
        {
            categoryId = s.GetProperty("categoryId").GetGuid(),
            name = new { en = "Electrician", bn = "ইলেকট্রিশিয়ান" },
            iconKey = s.GetProperty("iconKey").GetString(),
            serviceModel = s.GetProperty("serviceModel").GetString(),
            requiredLevel = s.GetProperty("requiredLevel").GetInt32(),
            searchRadiusM = s.GetProperty("searchRadiusM").GetInt32(),
            published = true,
            licenceRequirement = requirement,
            licenceTypeId = type,
        });
    }

    private async Task<int> Remind()
    {
        using var scope = api.Services.CreateScope();
        return await scope.ServiceProvider.GetRequiredService<IMediator>().Send(new RemindLicences(), CancellationToken.None);
    }

    [Fact]
    public async Task An_admin_names_licence_types_and_a_service_asks_for_one()
    {
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "  ", bn = "x" } })).Status);
        var made = await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = " Electrical licence ", bn = "বৈদ্যুতিক লাইসেন্স" } });
        Assert.Equal((HttpStatusCode.Created, "Electrical licence", true), (made.Status, made.Body.GetProperty("name").GetProperty("en").GetString(), made.Body.GetProperty("active").GetBoolean()));
        var id = made.Body.GetProperty("id").GetGuid();
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Put, $"{Types}/{Guid.NewGuid()}", catalog, new { name = new { en = "A", bn = "B" } })).Status);
        var renamed = await api.Call(HttpMethod.Put, $"{Types}/{id}", catalog, new { name = new { en = "Wiring licence", bn = "ওয়্যারিং লাইসেন্স" }, active = false });
        Assert.False(renamed.Body.GetProperty("active").GetBoolean());
        Assert.Equal(HttpStatusCode.OK, (await api.Call(HttpMethod.Put, $"{Types}/{id}", catalog, new { name = new { en = "Wiring licence", bn = "ওয়্যারিং লাইসেন্স" }, active = false })).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = " wiring LICENCE", bn = "অন্য" } })).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "Other", bn = "ওয়্যারিং লাইসেন্স" } })).Status);
        var list = await api.Call(HttpMethod.Get, Types, catalog);
        Assert.Equal("Wiring licence", Assert.Single(list.Body.GetProperty("items").EnumerateArray()).GetProperty("name").GetProperty("en").GetString());
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, Types, w.Customer.Token)).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await Rule("required", null)).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await Rule("sometimes", id)).Status);
        Assert.Equal(HttpStatusCode.NotFound, (await Rule("required", Guid.NewGuid())).Status);
        var saved = await Rule("optional", id);
        Assert.Equal(("optional", id), (saved.Body.GetProperty("licenceRequirement").GetString(), saved.Body.GetProperty("licenceTypeId").GetGuid()));
    }

    [Fact]
    public async Task A_partner_adds_a_licence_an_admin_checks_it_and_customers_see_when_it_lapses()
    {
        Assert.Empty((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items").EnumerateArray());
        Assert.False(await CardSaysExpired());
        var type = (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "Electrical licence", bn = "বৈদ্যুতিক লাইসেন্স" } })).Body.GetProperty("id").GetGuid();
        await Rule("required", type);
        Assert.True(await CardSaysExpired());
        var missing = Assert.Single((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items").EnumerateArray());
        Assert.Equal(("missing", true, "Electrical licence"), (missing.GetProperty("status").GetString(), missing.GetProperty("expired").GetBoolean(), missing.GetProperty("licenceName").GetProperty("en").GetString()));
        var front = await api.Avatar(w.Provider.Token, "provider", "licence");
        var back = await api.Avatar(w.Provider.Token, "provider", "licence");
        var avatar = await api.Avatar(w.Provider.Token, "provider");
        object Body(params Guid[] media) => new { number = " DK-0123 ", expiresOn = Today(10), mediaIds = media };
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", Body())));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", Body(front, front))));
        var lapsed = new { number = "DK-0123", expiresOn = Today(-1), mediaIds = new[] { front } };
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", lapsed)));
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{MerchantSteps.HomeSalon}", Body(front))));
        Assert.Equal("UPLOAD_INVALID", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", Body(avatar))));
        var saved = Assert.Single((await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", Body(front, back))).Body.GetProperty("items").EnumerateArray());
        Assert.Equal(("pending", "DK-0123", 2), (saved.GetProperty("status").GetString(), saved.GetProperty("number").GetString(), saved.GetProperty("mediaIds").GetArrayLength()));
        Assert.False(await CardSaysExpired());
        var root = $"/v1/admin/verifications/{w.Provider.Id}/licences";
        Assert.Equal(Today(10), Assert.Single((await api.Call(HttpMethod.Get, root, reviewer)).Body.GetProperty("items").EnumerateArray()).GetProperty("expiresOn").GetString());
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, $"{root}/{Electrician}/reject", reviewer, new { reason = "  " })).Status);
        var rejected = await api.Call(HttpMethod.Post, $"{root}/{Electrician}/reject", reviewer, new { reason = "Number does not match" });
        Assert.Equal("Number does not match", rejected.Body.GetProperty("items")[0].GetProperty("rejectionReason").GetString());
        Assert.True(await CardSaysExpired());
        Assert.Equal("ITEM_NOT_PENDING", Code(await api.Call(HttpMethod.Post, $"{root}/{Electrician}/approve", reviewer)));
        await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", Body(front, back));
        Assert.Equal("approved", (await api.Call(HttpMethod.Post, $"{root}/{Electrician}/approve", reviewer)).Body.GetProperty("items")[0].GetProperty("status").GetString());
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, root, w.Provider.Token)).Status);
        await api.Sql($"UPDATE verification.licences SET expires_on = '{Today(-1)}'");
        Assert.True(await CardSaysExpired());
        Assert.True((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items")[0].GetProperty("expired").GetBoolean());
    }

    [Fact]
    public async Task Reminders_go_out_at_30_7_and_1_days_and_weekly_after_expiry()
    {
        Assert.Equal(0, await Remind());
        var type = (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "Electrical licence", bn = "বৈদ্যুতিক লাইসেন্স" } })).Body.GetProperty("id").GetGuid();
        await Rule("optional", type);
        var photo = await api.Avatar(w.Provider.Token, "provider", "licence");
        await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { number = "DK-1", expiresOn = Today(40), mediaIds = new[] { photo } });
        Assert.Equal(0, await Remind());
        int[] expected = [1, 0, 1, 1, 1, 0, 1];
        int[] advance = [11, 0, 23, 5, 2, 6, 1];
        for (var i = 0; i < expected.Length; i++)
        {
            api.Clock.Advance(TimeSpan.FromDays(advance[i]));
            Assert.True(expected[i] == await Remind(), $"step {i}");
        }

        // The scheduled job sends the same request, so a run on the same day finds nothing new.
        var job = new LicenceRemindersJob(api.Services.GetRequiredService<IServiceScopeFactory>());
        Assert.Equal("verification.licence_reminders", job.Name);
        await job.Run(CancellationToken.None);
        Assert.Equal(0, await Remind());
    }

    [Fact]
    public async Task The_admin_picks_the_reminder_days_and_the_gap_after_expiry()
    {
        var admin = api.Api.Token("super_admin");
        Task<(HttpStatusCode Status, JsonElement Body)> Set(string key, string value) =>
            api.Call(HttpMethod.Put, $"/v1/admin/settings/{key}", admin, new { value });
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await Set("verification.licence_reminder_days", "7,7")).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await Set("verification.licence_expired_repeat_days", "0")).Status);
        Assert.Equal(HttpStatusCode.OK, (await Set("verification.licence_reminder_days", "3,60")).Status);
        Assert.Equal(HttpStatusCode.OK, (await Set("verification.licence_expired_repeat_days", "2")).Status);
        var type = (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "Gas licence", bn = "গ্যাস লাইসেন্স" } })).Body.GetProperty("id").GetGuid();
        await Rule("optional", type);
        var photo = await api.Avatar(w.Provider.Token, "provider", "licence");
        await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { number = "G-1", expiresOn = Today(70), mediaIds = new[] { photo } });

        // Reminders at 60 and 3 days left, the day after the end, then again two days later.
        Assert.Equal(0, await Remind());
        int[] expected = [1, 0, 1, 1, 0, 1];
        int[] advance = [10, 10, 47, 4, 1, 1];
        for (var i = 0; i < expected.Length; i++)
        {
            api.Clock.Advance(TimeSpan.FromDays(advance[i]));
            Assert.True(expected[i] == await Remind(), $"step {i}");
        }
    }

    [Fact]
    public async Task A_type_names_its_issuer_lists_its_services_and_may_skip_number_and_expiry()
    {
        object Type(object? issuedBy, bool? number = null, bool? expiry = null)
        {
            var body = new Dictionary<string, object?>
            {
                ["name"] = new { en = "Bar Council enrolment", bn = "বার কাউন্সিল নিবন্ধন" },
                ["issuedBy"] = issuedBy,
                ["asksNumber"] = number,
                ["asksExpiry"] = expiry,
            };
            return body.Where(p => p.Value is not null).ToDictionary();
        }
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Types, catalog, Type(new { en = "Bar Council", bn = " " }))).Status);
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Types, catalog, Type(new { en = new string('x', 81), bn = "বার" }))).Status);
        var made = await api.Call(HttpMethod.Post, Types, catalog, Type(new { en = " Bangladesh Bar Council ", bn = "বাংলাদেশ বার কাউন্সিল" }, expiry: false));
        var id = made.Body.GetProperty("id").GetGuid();
        Assert.Equal(("Bangladesh Bar Council", true, false, 0), (made.Body.GetProperty("issuedBy").GetProperty("en").GetString(),
            made.Body.GetProperty("asksNumber").GetBoolean(), made.Body.GetProperty("asksExpiry").GetBoolean(), made.Body.GetProperty("usedBy").GetArrayLength()));
        Assert.False((await api.Call(HttpMethod.Put, $"{Types}/{id}", catalog, Type(null, expiry: false))).Body.TryGetProperty("issuedBy", out _));
        await Rule("required", id);
        var used = Assert.Single((await api.Call(HttpMethod.Get, Types, catalog)).Body.GetProperty("items").EnumerateArray()).GetProperty("usedBy");
        Assert.Equal(("Electrician", "required"), (used[0].GetProperty("name").GetProperty("en").GetString(), used[0].GetProperty("requirement").GetString()));

        var asked = Assert.Single((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items").EnumerateArray());
        Assert.Equal((true, false), (asked.GetProperty("asksNumber").GetBoolean(), asked.GetProperty("asksExpiry").GetBoolean()));
        var photo = await api.Avatar(w.Provider.Token, "provider", "licence");
        Assert.Equal("VALIDATION_FAILED", Code(await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { mediaIds = new[] { photo } })));
        // An end date the type does not ask for is dropped, so the licence never lapses.
        var saved = (await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { number = "BC-77", expiresOn = Today(-3), mediaIds = new[] { photo } })).Body.GetProperty("items")[0];
        Assert.Equal(("BC-77", false, false), (saved.GetProperty("number").GetString(), saved.TryGetProperty("expiresOn", out _), saved.GetProperty("expired").GetBoolean()));
        Assert.False(await CardSaysExpired());

        await api.Call(HttpMethod.Put, $"{Types}/{id}", catalog, Type(null, number: false, expiry: false));
        var plain = (await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { number = "ignored", mediaIds = new[] { photo } })).Body.GetProperty("items")[0];
        Assert.Equal((false, "pending"), (plain.TryGetProperty("number", out _), plain.GetProperty("status").GetString()));
        api.Clock.Advance(TimeSpan.FromDays(400));
        Assert.Equal(0, await Remind());
    }

    [Fact]
    public async Task A_type_that_stops_asking_for_an_end_date_lets_the_old_one_lapse_no_more()
    {
        var type = (await api.Call(HttpMethod.Post, Types, catalog, new { name = new { en = "Trade licence", bn = "ট্রেড লাইসেন্স" } })).Body.GetProperty("id").GetGuid();
        await Rule("required", type);
        var photo = await api.Avatar(w.Provider.Token, "provider", "licence");
        await w.AsProvider(HttpMethod.Put, $"{Mine}/{Electrician}", new { number = "TL-9", expiresOn = Today(5), mediaIds = new[] { photo } });
        await api.Sql($"UPDATE verification.licences SET expires_on = '{Today(-5)}'");
        Assert.True(Assert.Single((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items").EnumerateArray()).GetProperty("expired").GetBoolean());
        Assert.True(await CardSaysExpired());

        await api.Call(HttpMethod.Put, $"{Types}/{type}", catalog, new { name = new { en = "Trade licence", bn = "ট্রেড লাইসেন্স" }, asksExpiry = false });
        var kept = Assert.Single((await w.AsProvider(HttpMethod.Get, Mine)).Body.GetProperty("items").EnumerateArray());
        Assert.Equal((Today(-5), false), (kept.GetProperty("expiresOn").GetString(), kept.GetProperty("expired").GetBoolean()));
        Assert.False(await CardSaysExpired());
        Assert.Equal(0, await Remind());
    }
}
