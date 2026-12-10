using System.Net;
using System.Text.RegularExpressions;
using PAO.TestKit;
using static PAO.IntegrationTests.Areas.BookingWorld;

namespace PAO.IntegrationTests.Areas;

/// <summary>The ids one account owns in the sweep.</summary>
public sealed record OwnedIds(Guid Address, Guid Booking, Guid Completed, Guid CustomerNote, Guid ProviderNote, Guid CustomerUpload, Guid ProviderUpload, Guid Subscription, Guid InboxMessage, Guid MenuPhoto, Guid Call);

/// <summary>
/// Insecure direct object references (ASVS V4.2.1): every customer and provider route of the
/// contract with an owned path id is called by another account of the same role, which must
/// learn nothing: 404 or 403, never the owner's data or a state error that confirms the id.
/// </summary>
public sealed partial class CrossAccountTests : IAsyncLifetime
{
    private static readonly Guid Proposal = Guid.Parse("0190f3a0-0000-7000-8000-000000000001");
    private static readonly string Later = DateTime.UtcNow.AddDays(5).ToString("yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture);
    private static readonly object Report = new { reason = "late", description = "Arrived two hours late." };
    private static readonly object Address = new { label = "home", line1 = "House 1", area = "Gulshan", location = new { lat = 23.79, lng = 90.41 } };

    // Path ids that name public records (the catalog, provider profiles), not owned ones.
    private static readonly string[] PublicIds = ["{serviceId}", "{providerId}"];

    // Reviews answer one conflict for any booking the caller may not review (unknown,
    // unfinished or someone else's), so the answer confirms nothing either.
    private static readonly HashSet<string> UniformConflict =
        ["POST /v1/customer/bookings/{bookingId}/review", "POST /v1/provider/jobs/{bookingId}/review"];

    private static readonly Dictionary<string, (Func<OwnedIds, string> Path, object? Body)> Cases = new(StringComparer.Ordinal)
    {
        ["PUT /v1/customer/addresses/{addressId}"] = (o => $"/v1/customer/addresses/{o.Address}", Address),
        ["DELETE /v1/customer/addresses/{addressId}"] = (o => $"/v1/customer/addresses/{o.Address}", null),
        ["POST /v1/customer/addresses/{addressId}/default"] = (o => $"/v1/customer/addresses/{o.Address}/default", null),
        ["GET /v1/customer/bookings/{bookingId}"] = (o => $"/v1/customer/bookings/{o.Booking}", null),
        ["GET /v1/customer/bookings/{bookingId}/start-code"] = (o => $"/v1/customer/bookings/{o.Booking}/start-code", null),
        ["POST /v1/customer/bookings/{bookingId}/cancel"] = (o => $"/v1/customer/bookings/{o.Booking}/cancel", new { reason = "other" }),
        ["POST /v1/customer/bookings/{bookingId}/extras/decision"] = (o => $"/v1/customer/bookings/{o.Booking}/extras/decision", new { proposalId = Proposal, approve = true }),
        ["GET /v1/customer/bookings/{bookingId}/receipt"] = (o => $"/v1/customer/bookings/{o.Booking}/receipt", null),
        ["POST /v1/customer/bookings/{bookingId}/review"] = (o => $"/v1/customer/bookings/{o.Completed}/review", new { stars = 5 }),
        ["POST /v1/customer/bookings/{bookingId}/reports"] = (o => $"/v1/customer/bookings/{o.Booking}/reports", Report),
        ["POST /v1/customer/bookings/{bookingId}/calls"] = (o => $"/v1/customer/bookings/{o.Booking}/calls", null),
        ["GET /v1/customer/bookings/{bookingId}/calls"] = (o => $"/v1/customer/bookings/{o.Booking}/calls", null),
        ["POST /v1/customer/calls/{callId}/answer"] = (o => $"/v1/customer/calls/{o.Call}/answer", null),
        ["POST /v1/customer/calls/{callId}/end"] = (o => $"/v1/customer/calls/{o.Call}/end", null),
        ["POST /v1/provider/jobs/{bookingId}/calls"] = Job("calls"),
        ["GET /v1/provider/jobs/{bookingId}/calls"] = (o => $"/v1/provider/jobs/{o.Booking}/calls", null),
        ["POST /v1/provider/calls/{callId}/answer"] = (o => $"/v1/provider/calls/{o.Call}/answer", null),
        ["POST /v1/provider/calls/{callId}/end"] = (o => $"/v1/provider/calls/{o.Call}/end", null),
        ["GET /v1/customer/bookings/{bookingId}/shopping-list"] = (o => $"/v1/customer/bookings/{o.Booking}/shopping-list", null),
        ["POST /v1/customer/inbox/{messageId}/read"] = (o => $"/v1/customer/inbox/{o.InboxMessage}/read", null),
        ["POST /v1/customer/notifications/{notificationId}/read"] = (o => $"/v1/customer/notifications/{o.CustomerNote}/read", null),
        ["POST /v1/customer/uploads/{mediaId}/confirm"] = (o => $"/v1/customer/uploads/{o.CustomerUpload}/confirm", null),
        ["GET /v1/provider/jobs/{bookingId}"] = (o => $"/v1/provider/jobs/{o.Booking}", null),
        ["POST /v1/provider/jobs/{bookingId}/accept"] = Job("accept"),
        ["POST /v1/provider/jobs/{bookingId}/reject"] = Job("reject", new { reason = "busy" }),
        ["POST /v1/provider/jobs/{bookingId}/on-the-way"] = Job("on-the-way"),
        ["POST /v1/provider/jobs/{bookingId}/arrived"] = Job("arrived"),
        ["POST /v1/provider/jobs/{bookingId}/start"] = Job("start", new { code = "1234" }),
        ["POST /v1/provider/jobs/{bookingId}/extras"] = Job("extras", new { items = new[] { new { subServiceId = Fan, quantity = 1 } } }),
        ["POST /v1/provider/jobs/{bookingId}/complete"] = Job("complete", new { cashReceived = true }),
        ["POST /v1/provider/jobs/{bookingId}/cancel"] = Job("cancel", new { reason = "emergency" }),
        ["POST /v1/provider/jobs/{bookingId}/review"] = (o => $"/v1/provider/jobs/{o.Completed}/review", new { stars = 4 }),
        ["POST /v1/provider/jobs/{bookingId}/reports"] = Job("reports", Report),
        ["GET /v1/provider/jobs/{bookingId}/receipt"] = (o => $"/v1/provider/jobs/{o.Booking}/receipt", null),
        ["GET /v1/provider/jobs/{bookingId}/shopping-list"] = (o => $"/v1/provider/jobs/{o.Booking}/shopping-list", null),
        ["PUT /v1/provider/jobs/{bookingId}/shopping-receipt"] = (o => $"/v1/provider/jobs/{o.Booking}/shopping-receipt", new { amountPaisa = 10_000, mediaIds = new[] { Proposal } }),
        ["DELETE /v1/provider/catering/photos/{photoId}"] = (o => $"/v1/provider/catering/photos/{o.MenuPhoto}", null),
        ["POST /v1/provider/notifications/{notificationId}/read"] = (o => $"/v1/provider/notifications/{o.ProviderNote}/read", null),
        ["GET /v1/customer/subscriptions/{subscriptionId}"] = (o => $"/v1/customer/subscriptions/{o.Subscription}", null),
        ["POST /v1/customer/subscriptions/{subscriptionId}/pause"] = (o => $"/v1/customer/subscriptions/{o.Subscription}/pause", null),
        ["POST /v1/customer/subscriptions/{subscriptionId}/resume"] = (o => $"/v1/customer/subscriptions/{o.Subscription}/resume", null),
        ["POST /v1/customer/subscriptions/{subscriptionId}/cancel"] = (o => $"/v1/customer/subscriptions/{o.Subscription}/cancel", null),
        ["PUT /v1/customer/subscriptions/{subscriptionId}/deliveries/{date}"] = (o => $"/v1/customer/subscriptions/{o.Subscription}/deliveries/{Later}", new { skip = true }),
        ["GET /v1/provider/subscriptions/{subscriptionId}"] = (o => $"/v1/provider/subscriptions/{o.Subscription}", null),
        ["POST /v1/provider/subscriptions/{subscriptionId}/accept"] = (o => $"/v1/provider/subscriptions/{o.Subscription}/accept", null),
        ["POST /v1/provider/subscriptions/{subscriptionId}/decline"] = (o => $"/v1/provider/subscriptions/{o.Subscription}/decline", new { reason = "busy" }),
        ["POST /v1/provider/subscriptions/{subscriptionId}/deliveries/{date}/decline"] = (o => $"/v1/provider/subscriptions/{o.Subscription}/deliveries/{Later}/decline", null),
        ["POST /v1/provider/uploads/{mediaId}/confirm"] = (o => $"/v1/provider/uploads/{o.ProviderUpload}/confirm", null),
    };

    private PeopleApi api = null!;
    private string url = string.Empty;

    public async ValueTask InitializeAsync() => api = await PeopleApi.Start(url = await TestDatabases.CreateMigrated());

    public async ValueTask DisposeAsync()
    {
        await api.DisposeAsync();
        await TestDatabases.Drop(url);
    }

    private static (Func<OwnedIds, string>, object?) Job(string action, object? body = null) =>
        (o => $"/v1/provider/jobs/{o.Booking}/{action}", body);

    /// <summary>Every customer or provider operation whose path holds an owned id, read from the bundled contract.</summary>
    public static IReadOnlyList<string> OwnedRoutes()
    {
        var routes = new List<string>();
        string? path = null;
        foreach (var line in File.ReadLines(Hosts.Paths.Spec))
        {
            if (PathLine().Match(line) is { Success: true } p)
            {
                path = p.Groups[1].Value;
            }
            else if (MethodLine().Match(line) is { Success: true } m && path is not null
                && OwnedPath().IsMatch(path) && !PublicIds.Any(path.Contains))
            {
                routes.Add($"{m.Groups[1].Value.ToUpperInvariant()} {path}");
            }
        }
        return [.. routes.Order(StringComparer.Ordinal)];
    }

    [Fact]
    public void Has_a_case_for_every_owned_id_route_in_the_contract() =>
        Assert.Equal(OwnedRoutes(), Cases.Keys.Order(StringComparer.Ordinal));

    [Fact]
    public async Task Another_account_of_the_same_role_gets_nothing()
    {
        var w = await Create(api);
        var completed = await w.Completed("idor-done");
        var booking = await w.Book("idor-booking");
        Assert.Equal(HttpStatusCode.OK, (await w.Job(booking, "accept")).Status);
        var call = Guid.Parse((await w.AsCustomer(HttpMethod.Post, $"/v1/customer/bookings/{booking}/calls")).Body.GetProperty("details").GetProperty("id").GetString()!);
        await w.Relay();
        var owned = new OwnedIds(
            w.AddressId, booking, completed,
            await FirstNotification(w.Customer.Token, "customer"), await FirstNotification(w.Provider.Token, "provider"),
            await api.Avatar(w.Customer.Token, "customer"), await api.Avatar(w.Provider.Token, "provider"), await Subscription(w),
            await InboxMessage(w), await MenuPhoto(w), call);
        var strangers = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["customer"] = (await NewCustomer(api, "01812345699")).Customer.Token,
            ["provider"] = (await VerifiedProvider(api, "01712345698", Electrician)).Token,
        };
        Assert.Equal(HttpStatusCode.OK, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{booking}")).Status);
        Assert.Equal(HttpStatusCode.OK, (await w.AsProvider(HttpMethod.Get, $"/v1/provider/jobs/{booking}")).Status);
        var leaks = new List<string>();
        foreach (var (route, (path, body)) in Cases)
        {
            var method = new HttpMethod(route.Split(' ')[0]);
            var r = await w.Send(method, path(owned), strangers[route.Split('/')[2]], body, "idor-" + route.GetHashCode(StringComparison.Ordinal));
            var expected = UniformConflict.Contains(route)
                ? r.Status == HttpStatusCode.Conflict && PeopleApi.Code(r.Body) == "REVIEW_NOT_ALLOWED"
                : r.Status is HttpStatusCode.NotFound or HttpStatusCode.Forbidden;
            if (!expected)
            {
                leaks.Add($"{route}: {(int)r.Status} {r.Body}");
            }
        }
        Assert.Empty(leaks);
        Assert.Equal(HttpStatusCode.OK, (await w.AsCustomer(HttpMethod.Get, $"/v1/customer/bookings/{booking}")).Status);
    }

    /// <summary>A requested daily subscription between the two parties, written straight to the table.</summary>
    private async Task<Guid> Subscription(BookingWorld w)
    {
        var id = Guid.CreateVersion7();
        await api.Sql($"""
            INSERT INTO booking.subscriptions (id, customer_id, provider_id, service_id, service_name_en, service_name_bn, customer_name,
                customer_phone, provider_name, provider_phone, address_id, address_area, address_line1, address_lat, address_lng, items,
                total_paisa, unit, pattern, window_start, window_end, cutoff, start_date, status, idempotency_key)
            VALUES ('{id}', '{w.Customer.Id}', '{w.Provider.Id}', '{DeliveryFlowTests.Lunch}', 'Office lunch', 'অফিস লাঞ্চ', 'Nusrat',
                '+8801812345602', 'Rafiq', '+8801712345601', '{w.AddressId}', 'Banani', 'House 12', 23.79, 90.40, '[]',
                0, 'meals', 'daily', '12:00', '13:00', '20:00', '{Later}', 'requested', 'idor-subscription')
            """);
        return id;
    }

    /// <summary>An offer in the customer's inbox, written straight to the tables.</summary>
    private async Task<Guid> InboxMessage(BookingWorld w)
    {
        var (campaign, id) = (Guid.CreateVersion7(), Guid.CreateVersion7());
        await api.Sql($"""
            INSERT INTO notification.inbox_campaigns (id, kind, title, body, audience, customer_id, send_at, status, created_by)
            VALUES ('{campaign}', 'message', 'Hello', 'Welcome', 'one', '{w.Customer.Id}', now(), 'sent', '{w.Customer.Id}');
            INSERT INTO notification.inbox_messages (id, recipient_id, campaign_id, kind, title, body)
            VALUES ('{id}', '{w.Customer.Id}', '{campaign}', 'message', 'Hello', 'Welcome');
            """);
        return id;
    }

    /// <summary>A pending menu photo of the provider, written straight to the table.</summary>
    private async Task<Guid> MenuPhoto(BookingWorld w)
    {
        var id = Guid.CreateVersion7();
        await api.Sql($"INSERT INTO provider.menu_photos (id, provider_id, media_id) VALUES ('{id}', '{w.Provider.Id}', '{Guid.CreateVersion7()}')");
        return id;
    }

    private async Task<Guid> FirstNotification(string token, string side)
    {
        var items = (await api.Call(HttpMethod.Get, $"/v1/{side}/notifications", token)).Body.GetProperty("items");
        Assert.True(items.GetArrayLength() > 0, $"no {side} notification");
        return Guid.Parse(items[0].GetProperty("id").GetString()!);
    }

    [GeneratedRegex(@"^  (/v1/[^:]+):\s*$")]
    private static partial Regex PathLine();

    [GeneratedRegex(@"^    (get|put|post|patch|delete):\s*$")]
    private static partial Regex MethodLine();

    [GeneratedRegex(@"^/v1/(customer|provider)/.*\{")]
    private static partial Regex OwnedPath();
}
