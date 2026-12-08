using System.Net;
using System.Text;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using PAO.Infrastructure.Testing;
using PAO.TestKit;

namespace PAO.IntegrationTests.Areas;

/// <summary>Free in-app calls between the two sides of an active booking (C74, M40; ADR-0053).</summary>
public sealed class CallApiTests : IAsyncLifetime
{
    private PeopleApi api = null!;
    private string url = string.Empty;
    private BookingWorld w = null!;

    public async ValueTask InitializeAsync()
    {
        api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());
        w = await BookingWorld.Create(api, "01712345621", "01812345622");
    }

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private static string? Code((HttpStatusCode, JsonElement Body) r) => PeopleApi.Code(r.Body);

    private static string Status((HttpStatusCode, JsonElement Body) r) =>
        (r.Body.TryGetProperty("details", out var call) ? call : r.Body).GetProperty("status").GetString()!;

    private static Guid CallId((HttpStatusCode, JsonElement Body) r) => Guid.Parse(r.Body.GetProperty("details").GetProperty("id").GetString()!);

    private static JsonElement Claims(string token)
    {
        var part = token.Split('.')[1].Replace('-', '+').Replace('_', '/');
        return JsonDocument.Parse(Encoding.UTF8.GetString(Convert.FromBase64String(part.PadRight(part.Length + ((4 - (part.Length % 4)) % 4), '=')))).RootElement;
    }

    private IReadOnlyList<CapturedPush> Pushes(string token) => api.Services.GetRequiredService<IPushCapture>().SentTo(token);

    [Fact]
    public async Task The_customer_rings_the_provider_who_answers_and_hangs_up()
    {
        await w.AsProvider(HttpMethod.Put, "/v1/provider/device-token", new { token = "tok-call-provider", platform = "android" });
        var id = await w.Book("call-1");
        Assert.Equal("CALL_NOT_ALLOWED", Code(await w.AsCustomer(HttpMethod.Post, $"/v1/customer/bookings/{id}/calls")));
        Assert.Equal(HttpStatusCode.OK, (await w.Job(id, "accept")).Status);
        var started = await w.AsCustomer(HttpMethod.Post, $"/v1/customer/bookings/{id}/calls");
        Assert.Equal((HttpStatusCode.Created, "ringing"), (started.Status, Status(started)));
        var call = CallId(started);
        var claims = Claims(started.Body.GetProperty("token").GetString()!);
        Assert.Equal(("devkey", w.Customer.Id.ToString(), $"call-{call}"), (claims.GetProperty("iss").GetString(), claims.GetProperty("sub").GetString(), claims.GetProperty("video").GetProperty("room").GetString()));
        Assert.Equal("ws://localhost:7880", started.Body.GetProperty("url").GetString());
        await w.Relay();
        var ring = Assert.Single(Pushes("tok-call-provider"), p => p.Data["type"] == "call_from_customer");
        Assert.Equal((call.ToString(), id.ToString()), (ring.Data["callId"], ring.Data["bookingId"]));
        Assert.Equal(ring.Title, ring.Data["title"]);
        Assert.Equal("CALL_ENDED", Code(await w.AsCustomer(HttpMethod.Post, $"/v1/customer/calls/{call}/answer")));
        var answered = await w.AsProvider(HttpMethod.Post, $"/v1/provider/calls/{call}/answer");
        Assert.Equal("answered", Status(answered));
        Assert.Equal(w.Provider.Id.ToString(), Claims(answered.Body.GetProperty("token").GetString()!).GetProperty("sub").GetString());
        Assert.Equal("answered", Status(await w.AsProvider(HttpMethod.Post, $"/v1/provider/calls/{call}/answer")));
        Assert.Equal("ended", Status(await w.AsCustomer(HttpMethod.Post, $"/v1/customer/calls/{call}/end")));
        Assert.Equal("ended", Status(await w.AsProvider(HttpMethod.Post, $"/v1/provider/calls/{call}/end")));
        var log = (await w.AsProvider(HttpMethod.Get, $"/v1/provider/jobs/{id}/calls")).Body.GetProperty("items");
        Assert.Equal(("customer", true), (log[0].GetProperty("callerSide").GetString(), log[0].TryGetProperty("answeredAt", out _)));
    }

    [Fact]
    public async Task A_call_given_up_is_missed_one_refused_is_declined_and_strangers_see_nothing()
    {
        await w.AsCustomer(HttpMethod.Put, "/v1/customer/device-token", new { token = "tok-call-customer", platform = "ios" });
        var id = await w.Book("call-2");
        Assert.Equal(HttpStatusCode.OK, (await w.Job(id, "accept")).Status);
        var missed = CallId(await w.AsProvider(HttpMethod.Post, $"/v1/provider/jobs/{id}/calls"));
        Assert.Equal("missed", Status(await w.AsProvider(HttpMethod.Post, $"/v1/provider/calls/{missed}/end")));
        var declined = CallId(await w.AsProvider(HttpMethod.Post, $"/v1/provider/jobs/{id}/calls"));
        Assert.Equal("declined", Status(await w.AsCustomer(HttpMethod.Post, $"/v1/customer/calls/{declined}/end")));
        Assert.Equal("CALL_ENDED", Code(await w.AsCustomer(HttpMethod.Post, $"/v1/customer/calls/{declined}/answer")));
        await w.Relay();
        Assert.Equal(["call_from_provider", "missed_call_from_provider", "call_from_provider"], Pushes("tok-call-customer").Select(p => p.Data["type"]).Where(t => t.Contains("call", StringComparison.Ordinal)).ToArray());
        var stranger = await BookingWorld.NewCustomer(api, "01812345623");
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Post, $"/v1/customer/calls/{missed}/end", stranger.Customer.Token)).Status);
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Get, $"/v1/customer/bookings/{id}/calls", stranger.Customer.Token)).Status);
        Assert.Equal(["declined", "missed"], (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{id}/calls")).Body.GetProperty("items").EnumerateArray().Select(c => c.GetProperty("status").GetString()!).ToArray());
    }
}
