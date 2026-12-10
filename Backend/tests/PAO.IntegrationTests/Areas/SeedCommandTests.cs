using System.Text.Json;
using PAO.Migrator;

namespace PAO.IntegrationTests.Areas;

public sealed class SeedCommandTests(MigratedDatabase database) : IClassFixture<MigratedDatabase>
{
    // Production refuses the console SMS and log push adapters and the dev LiveKit keys; the FCM file is read only on first push.
    private System.Collections.Hashtable Prod()
    {
        var env = Hosts.Environment(database.Url, "prod");
        env["SMS_ADAPTER"] = "sslwireless";
        env["SSLWIRELESS_API_TOKEN"] = "token";
        env["SSLWIRELESS_SID"] = "sid";
        env["PUSH_ADAPTER"] = "fcm";
        env["FCM_CREDENTIALS_FILE"] = "/nonexistent/fcm.json";
        env["LIVEKIT_URL"] = "wss://calls.example";
        env["LIVEKIT_API_KEY"] = "key";
        env["LIVEKIT_API_SECRET"] = new string('s', 32);
        return env;
    }

    [Fact]
    public async Task Seed_adds_the_demo_admins_outside_production_with_a_password()
    {
        var env = Hosts.Environment(database.Url);
        env["SEED_ADMIN_PASSWORD"] = "demo password 123";
        var output = new StringWriter();
        Assert.Equal(0, await new[] { "seed" }.RunMigrator(env, Hosts.Paths.Migrations, output, () => SeedCommand.Run(Hosts.Paths, env, output)));
        Assert.Equal(0, await SeedCommand.Run(Hosts.Paths, env, output));
        Assert.Contains("migrate seed: 4 admins", output.ToString(), StringComparison.Ordinal);
        var prod = Prod();
        prod["SEED_ADMIN_PASSWORD"] = "demo password 123";
        var quiet = new StringWriter();
        Assert.Equal(0, await SeedCommand.Run(Hosts.Paths, prod, quiet));
        Assert.DoesNotContain("admins", quiet.ToString(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task Perf_seed_prints_the_load_test_fixture_and_refuses_production()
    {
        var env = Hosts.Environment(database.Url);
        Assert.Equal(0, await SeedCommand.Run(Hosts.Paths, env, new StringWriter()));
        var output = new StringWriter();
        Assert.Equal(0, await new[] { "perf-seed", "3" }.RunMigrator(env, Hosts.Paths.Migrations, output, null, n => PerfSeedCommand.Run(Hosts.Paths, env, n, output)));
        var fixture = JsonDocument.Parse(output.ToString()).RootElement;
        Assert.Equal(50, fixture.GetProperty("tokens").GetArrayLength());
        Assert.Equal(23.7937, fixture.GetProperty("lat").GetDouble());
        Assert.Equal(2, await new[] { "perf-seed", "0" }.RunMigrator(env, Hosts.Paths.Migrations, new StringWriter(), null, _ => Task.FromResult(0)));
        var refused = new StringWriter();
        Assert.Equal(1, await PerfSeedCommand.Run(Hosts.Paths, Prod(), 1, refused));
        Assert.Contains("refuses", refused.ToString(), StringComparison.Ordinal);
    }
}
