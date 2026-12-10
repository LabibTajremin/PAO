using System.Net;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using PAO.EF;
using PAO.TestKit;
using static PAO.IntegrationTests.Areas.BookingWorld;

namespace PAO.IntegrationTests.Areas;

/// <summary>The insights panel (A18, ADR-0054).</summary>
public sealed class AdminInsightsTests : IAsyncLifetime
{
    private PeopleApi api = null!;

    private string url = string.Empty;

    // Each test gets its own database: the counts it checks are its own.
    public async ValueTask InitializeAsync() => api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    [Fact]
    public async Task Counts_demand_supply_busy_hours_and_online_time()
    {
        // Noon in Dhaka, so the whole test stays inside one Dhaka day.
        api.Clock.Now = new DateTimeOffset(DateTime.UtcNow.Date.AddHours(6), TimeSpan.Zero);
        var w = await Create(api, "01712345691", "01812345691");
        await w.Completed("insight-done");
        var declined = await w.Book("insight-declined");
        await w.Job(declined, "reject", new { reason = "busy", note = "Another job" });
        await w.AsProvider(HttpMethod.Post, "/v1/provider/presence/online", MerchantSteps.Near);
        api.Clock.Advance(TimeSpan.FromSeconds(20));
        await w.AsProvider(HttpMethod.Post, "/v1/provider/presence/heartbeat", MerchantSteps.Near);
        // A phone that slept for five minutes counts only two heartbeat intervals.
        api.Clock.Advance(TimeSpan.FromMinutes(5));
        await w.AsProvider(HttpMethod.Post, "/v1/provider/presence/heartbeat", MerchantSteps.Near);
        using (var scope = api.Services.CreateScope())
        {
            await scope.ServiceProvider.GetRequiredService<PaoDbContext>().Database.ExecuteSqlAsync($"""
                INSERT INTO customer.places (id, kind, name_en, name_bn, area, search_text, location)
                VALUES ('r-banani', 'area', 'Banani', 'বনানী', '', 'banani', ST_SetSRID(ST_MakePoint(90.4066, 23.7937), 4326)::geography)
                """);
        }
        var r = await api.Call(HttpMethod.Get, "/v1/admin/insights", api.Api.Token("support_agent"));
        Assert.Equal(HttpStatusCode.OK, r.Status);
        var today = r.Body.GetProperty("today");
        Assert.Equal((2, 1, 1, 1, 80), (today.GetProperty("requested").GetInt32(), today.GetProperty("completed").GetInt32(),
            today.GetProperty("missed").GetInt32(), today.GetProperty("onlineNow").GetInt32(), today.GetProperty("averageOnlineSeconds").GetInt32()));
        var hours = r.Body.GetProperty("busyHours").EnumerateArray().Select(h => h.GetInt32()).ToList();
        Assert.Equal((24, 2, 2), (hours.Count, hours.Sum(), hours[12]));
        var electrician = r.Body.GetProperty("services").EnumerateArray().Single(s => s.GetProperty("serviceId").GetGuid() == Electrician);
        Assert.Equal((1, 2, 1), (electrician.GetProperty("providers").GetInt32(), electrician.GetProperty("today").GetInt32(), electrician.GetProperty("missed").GetInt32()));
        var area = r.Body.GetProperty("areas").EnumerateArray().Single();
        Assert.Equal(("Banani", 1, 2, false), (area.GetProperty("area").GetString(), area.GetProperty("providers").GetInt32(),
            area.GetProperty("requests").GetInt32(), area.GetProperty("short").GetBoolean()));
        var online = r.Body.GetProperty("online").EnumerateArray().Single();
        Assert.Equal((w.Provider.Id, 80, 1), (online.GetProperty("providerId").GetGuid(), online.GetProperty("seconds").GetInt32(), online.GetProperty("jobs").GetInt32()));
        Assert.Equal(r.Body.GetProperty("generatedAt").GetString(), (await api.Call(HttpMethod.Get, "/v1/admin/insights", api.Api.Token("verifier"))).Body.GetProperty("generatedAt").GetString());
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, "/v1/admin/insights", w.Customer.Token)).Status);
    }
}
