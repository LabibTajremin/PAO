using System.Net;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using PAO.EF;
using PAO.Infrastructure.Testing;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.IntegrationTests.Areas;

/// <summary>Campaigns (A16) filling the customer inbox (C75), ADR-0049.</summary>
public sealed class InboxApiTests(MigratedDatabase database) : IClassFixture<MigratedDatabase>, IAsyncLifetime
{
    private const string Campaigns = "/v1/admin/campaigns";
    private const string Inbox = "/v1/customer/inbox";
    private readonly Guid rahim = Guid.NewGuid();
    private readonly Guid karim = Guid.NewGuid();
    private readonly Guid salma = Guid.NewGuid();
    private readonly Guid service = Guid.NewGuid();
    private AreaApi api = null!;
    private string admin = string.Empty;

    public async ValueTask InitializeAsync()
    {
        api = await AreaApi.Start(database.Url);
        admin = api.Token("catalog_manager");
        await Sql($"""
            INSERT INTO customer.customers (id, name, phone, account_status) VALUES
                ('{rahim}', 'Rahim Uddin', '+8801711000001', 'active'), ('{karim}', 'Karim Ali', '+8801711000002', 'active'),
                ('{salma}', 'Salma', '+8801711000003', 'active'), ('{Guid.NewGuid()}', 'Gone', '+8801711000004', 'suspended');
            """);
        await Booked(rahim, "Gulshan 2", 40);
        await Booked(karim, "Banani", 1);
    }

    public async ValueTask DisposeAsync() => await api.DisposeAsync();

    private async Task Sql(string sql)
    {
        using var scope = api.Services.CreateScope();
        await scope.ServiceProvider.GetRequiredService<PaoDbContext>().Database.ExecuteSqlRawAsync(sql);
    }

    private Task Booked(Guid customer, string area, int daysAgo) => Sql($"""
        INSERT INTO booking.bookings (id, customer_id, provider_id, service_id, service_name_en, service_name_bn, service_model,
            customer_name, customer_phone, provider_name, provider_phone, address_id, address_area, address_line1, address_location,
            status, timing, accept_deadline, total_paisa, start_code, idempotency_key, created_at)
        VALUES ('{Guid.NewGuid()}', '{customer}', '{Guid.NewGuid()}', '{service}', 'Cleaning', 'ক্লিনিং', 'fixed', 'Rahim Uddin',
            '+8801711000001', 'Pro', '+8801811000001', '{Guid.NewGuid()}', '{area}', 'Road 1', 'POINT(90.4 23.8)',
            'completed', 'asap', now(), 100000, '1234', '{Guid.NewGuid()}', now() - interval '{daysAgo} days')
        """);

    private async Task<int> SendDue()
    {
        using var scope = api.Services.CreateScope();
        return await scope.ServiceProvider.GetRequiredService<IMediator>().Send(new SendDueCampaigns(), CancellationToken.None);
    }

    private static JsonElement[] Items(JsonElement body) => [.. body.GetProperty("items").EnumerateArray()];

    [Fact]
    public async Task An_offer_to_a_segment_reaches_only_idle_customers_with_their_name_and_own_code()
    {
        var me = api.Token(rahim, "customer");
        await api.Call(HttpMethod.Put, "/v1/customer/device-token", me, new { token = "tok-inbox-rahim-1", platform = "android" });
        var created = await api.Call(HttpMethod.Post, Campaigns, admin, new
        {
            kind = "offer",
            title = "{first_name}, 20% off",
            body = "Book a clean, {first_name}.",
            discountPercent = 20,
            codePrefix = "EID",
            audience = "segment",
            serviceId = service,
            area = "gulshan",
            idleDays = 30,
            push = true,
        });
        Assert.Equal((HttpStatusCode.Created, "scheduled"), (created.Status, created.Body.GetProperty("status").GetString()));
        Assert.Equal(1, await SendDue());
        var inbox = await api.Call(HttpMethod.Get, Inbox, me);
        var offer = Assert.Single(Items(inbox.Body));
        Assert.Equal(("Rahim, 20% off", "Book a clean, Rahim.", 1), (offer.GetProperty("title").GetString(), offer.GetProperty("body").GetString(), inbox.Body.GetProperty("unreadCount").GetInt32()));
        Assert.Matches("^EID-[A-Z2-9]{8}$", offer.GetProperty("code").GetString());
        Assert.True(offer.GetProperty("expiresAt").GetDateTimeOffset() > DateTimeOffset.UtcNow.AddDays(13));
        Assert.Equal("inbox", Assert.Single(api.Services.GetRequiredService<IPushCapture>().SentTo("tok-inbox-rahim-1")).Data["type"]);
        Assert.Empty(Items((await api.Call(HttpMethod.Get, Inbox, api.Token(karim, "customer"))).Body));
        Assert.Empty(Items((await api.Call(HttpMethod.Get, $"{Inbox}?kind=message", me)).Body));
        var id = offer.GetProperty("id").GetGuid();
        Assert.Equal(HttpStatusCode.NotFound, (await api.Call(HttpMethod.Post, $"{Inbox}/{id}/read", api.Token(karim, "customer"))).Status);
        Assert.Equal(HttpStatusCode.NoContent, (await api.Call(HttpMethod.Post, $"{Inbox}/{id}/read", me)).Status);
        Assert.True(Assert.Single(Items((await api.Call(HttpMethod.Get, Inbox, me)).Body)).GetProperty("read").GetBoolean());
        var sent = Items((await api.Call(HttpMethod.Get, Campaigns, admin)).Body).Single(c => c.GetProperty("id").GetGuid() == created.Body.GetProperty("id").GetGuid());
        Assert.Equal(("sent", 1, "EID"), (sent.GetProperty("status").GetString(), sent.GetProperty("recipients").GetInt32(), sent.GetProperty("input").GetProperty("codePrefix").GetString()));
        Assert.Equal(0, await SendDue());
    }

    [Fact]
    public async Task A_message_to_everyone_pages_through_every_active_customer_and_later_ones_wait()
    {
        await Sql("INSERT INTO customer.customers (id, name) SELECT gen_random_uuid(), 'Crowd ' || n FROM generate_series(1, 500) n");
        Assert.Equal(HttpStatusCode.Created, (await api.Call(HttpMethod.Post, Campaigns, admin, new { kind = "message", title = "Hello {first_name}", body = "Eid Mubarak", audience = "all" })).Status);
        await api.Call(HttpMethod.Post, Campaigns, admin, new { kind = "message", title = "Later", body = "Soon", audience = "one", customerId = salma, sendAt = DateTimeOffset.UtcNow.AddHours(1) });
        Assert.Equal(1, await SendDue());
        var salmaInbox = await api.Call(HttpMethod.Get, Inbox, api.Token(salma, "customer"));
        var hello = Assert.Single(Items(salmaInbox.Body));
        Assert.Equal(("Hello Salma", "message"), (hello.GetProperty("title").GetString(), hello.GetProperty("kind").GetString()));
        Assert.False(hello.TryGetProperty("code", out _));
        // Other tests of this class add customers to the same database, so count at least ours.
        var list = Items((await api.Call(HttpMethod.Get, Campaigns, admin)).Body).ToDictionary(c => c.GetProperty("input").GetProperty("title").GetString()!);
        Assert.Equal(("scheduled", 0), (list["Later"].GetProperty("status").GetString(), list["Later"].GetProperty("recipients").GetInt32()));
        Assert.True(list["Hello {first_name}"].GetProperty("recipients").GetInt32() >= 503);
        await api.Call(HttpMethod.Post, Campaigns, admin, new { kind = "message", title = "Second", body = "Two", audience = "one", customerId = salma });
        Assert.Equal(1, await SendDue());
        var first = await api.Call(HttpMethod.Get, $"{Inbox}?limit=1", api.Token(salma, "customer"));
        Assert.Equal("Second", Assert.Single(Items(first.Body)).GetProperty("title").GetString());
        var next = await api.Call(HttpMethod.Get, $"{Inbox}?limit=1&cursor={first.Body.GetProperty("nextCursor").GetString()}", api.Token(salma, "customer"));
        Assert.Equal("Hello Salma", Assert.Single(Items(next.Body)).GetProperty("title").GetString());
        Assert.False(next.Body.TryGetProperty("nextCursor", out _));
    }

    [Fact]
    public async Task Broken_campaigns_and_strangers_are_refused()
    {
        object[] broken =
        [
            new { kind = "offer", title = "T", body = "B", audience = "all" },
            new { kind = "message", title = "T", body = "B", audience = "all", discountPercent = 10 },
            new { kind = "message", title = "T", body = "B", audience = "segment" },
            new { kind = "message", title = "T", body = "B", audience = "one" },
            new { kind = "message", title = "T", body = "B", audience = "all", area = "x" },
            new { kind = "message", title = "  ", body = "B", audience = "all" },
            new { kind = "offer", title = "T", body = "B", audience = "all", discountPercent = 10, codePrefix = "bad prefix" },
            new { kind = "message", title = "T", body = "B", audience = "nobody" },
            new { kind = "message", title = "T", body = "B", audience = "all", sendAt = "2020-01-01T09:00:00Z" },
        ];
        foreach (var body in broken)
        {
            Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Post, Campaigns, admin, body)).Status);
        }
        Assert.Equal(HttpStatusCode.UnprocessableEntity, (await api.Call(HttpMethod.Get, $"{Inbox}?kind=spam", api.Token(rahim, "customer"))).Status);
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, Campaigns, api.Token(rahim, "customer"))).Status);
        Assert.Equal(HttpStatusCode.Forbidden, (await api.Call(HttpMethod.Get, Campaigns, api.Token("support_agent"))).Status);
    }
}
