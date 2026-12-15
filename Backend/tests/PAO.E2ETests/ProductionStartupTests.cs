using System.Net;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text.Json;
using PAO.E2ETests.Support;
using PAO.TestKit;

namespace PAO.E2ETests;

/// <summary>
/// The API started as Render starts it for the MVP: APP_ENV=prod, no SMS provider (every code
/// is the fixed one), FCM, LiveKit, migrations and the reference seed at start and a hosted S3 store that refuses bucket-wide settings.
/// Each failure a launch has hit becomes a case here.
/// </summary>
public sealed class ProductionStartupTests : IAsyncLifetime
{
    private const string FixedCode = "123456";
    private readonly Hosts hosts = new();
    private string databaseUrl = string.Empty;

    // Empty, as on a host whose only start step is the API itself: MIGRATE_ON_START builds it.
    public async ValueTask InitializeAsync() => databaseUrl = await TestDatabases.CreateEmpty();

    public async ValueTask DisposeAsync() => await TestDatabases.Drop(databaseUrl);

    [Fact]
    public async Task On_hosted_storage_without_sms_the_api_starts_and_the_fixed_code_signs_in()
    {
        using var storage = FakeStorage.Hosted();
        var http = Hosts.FreePort();
        using var api = hosts.Start("PAO.Core", Production(storage.Endpoint, http));
        Assert.Equal(HttpStatusCode.OK, (await Hosts.Poll($"http://127.0.0.1:{http}/readyz")).StatusCode);
        Assert.True(await hosts.Printed("SMS verification is OFF"));
        Assert.True(await hosts.Printed("database migrations applied at start"));
        Assert.True(await hosts.Printed("\"Outcome\":\"loaded\""));
        Assert.True(await hosts.Printed("\"Variable\":\"S3_ENSURE_ENCRYPTION\""));
        Assert.True(await hosts.Printed("\"Variable\":\"S3_PUBLIC_READ_POLICY\""));

        using var client = new HttpClient { BaseAddress = new Uri($"http://127.0.0.1:{http}") };
        const string phone = "+8801712345678";
        var request = await client.PostAsJsonAsync("/v1/auth/otp/request", new { phone, purpose = "login" });
        Assert.Equal(HttpStatusCode.Accepted, request.StatusCode);
        var wrong = await client.PostAsJsonAsync("/v1/auth/otp/verify", new { phone, code = "654321", app = "customer" });
        Assert.False(wrong.IsSuccessStatusCode);
        var verify = await client.PostAsJsonAsync("/v1/auth/otp/verify", new { phone, code = FixedCode, app = "customer" });
        Assert.Equal(HttpStatusCode.OK, verify.StatusCode);
        var token = JsonDocument.Parse(await verify.Content.ReadAsStringAsync()).RootElement.GetProperty("accessToken").GetString();
        Assert.False(string.IsNullOrEmpty(token));
        await Hosts.Stop(api);
    }

    [Fact]
    public async Task Paused_storage_stops_the_api_and_names_what_to_check()
    {
        using var storage = FakeStorage.Paused();
        using var api = hosts.Start("PAO.Core", Production(storage.Endpoint, Hosts.FreePort()));
        await api.WaitForExitAsync();
        Assert.Equal(1, api.ExitCode);
        Assert.True(await hosts.Printed("storage: bucket pao-net-test-private is not reachable"));
        Assert.True(await hosts.Printed("check S3_ENDPOINT, S3_ACCESS_KEY and S3_SECRET_KEY"));
    }

    [Fact]
    public async Task Production_without_livekit_names_the_variables_to_set()
    {
        using var storage = FakeStorage.Hosted();
        var env = Production(storage.Endpoint, Hosts.FreePort());
        env.Remove("LIVEKIT_URL");
        env.Remove("LIVEKIT_API_SECRET");
        using var api = hosts.Start("PAO.Core", env);
        await api.WaitForExitAsync();
        Assert.Equal(1, api.ExitCode);
        Assert.True(await hosts.Printed("LIVEKIT_URL must be a wss:// address"));
        Assert.True(await hosts.Printed("LIVEKIT_API_SECRET must be at least 32 characters"));
    }

    [Fact]
    public async Task Production_with_sms_on_needs_a_real_provider()
    {
        using var storage = FakeStorage.Hosted();
        var env = Production(storage.Endpoint, Hosts.FreePort());
        env["SMS_VERIFICATION_ENABLED"] = "true";
        using var api = hosts.Start("PAO.Core", env);
        await api.WaitForExitAsync();
        Assert.Equal(1, api.ExitCode);
        Assert.True(await hosts.Printed("production needs real SMS_ADAPTER and PUSH_ADAPTER"));
    }

    // The MVP launch values (docs/guides/launch-values.md, deployment.md §3.2.1).
    private Dictionary<string, string> Production(string storage, int http)
    {
        var env = TestSettings.Environment(databaseUrl, "prod");
        env["S3_ENDPOINT"] = storage;
        env["HTTP_ADDR"] = $"127.0.0.1:{http}";
        env["METRICS_ADDR"] = $"127.0.0.1:{Hosts.FreePort()}";
        env["SMS_VERIFICATION_ENABLED"] = "false";
        env["SMS_ADAPTER"] = "console";
        env["PUSH_ADAPTER"] = "fcm";
        env["FCM_CREDENTIALS_JSON"] = ServiceAccount();
        env["LIVEKIT_URL"] = "wss://pao-test.livekit.cloud";
        env["LIVEKIT_API_KEY"] = "APIpaotest";
        env["LIVEKIT_API_SECRET"] = new string('s', 40);
        env["JOBS_IN_API"] = "true";
        env["MIGRATE_ON_START"] = "true";
        env["SEED_ON_START"] = "true";
        return env;
    }

    private static string ServiceAccount()
    {
        using var rsa = RSA.Create(2048);
        return JsonSerializer.Serialize(new Dictionary<string, string>
        {
            ["project_id"] = "pao-test",
            ["client_email"] = "fcm@pao.test",
            ["private_key"] = rsa.ExportPkcs8PrivateKeyPem(),
        });
    }
}
