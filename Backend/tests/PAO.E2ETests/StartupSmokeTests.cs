using System.Net;
using PAO.E2ETests.Support;
using PAO.TestKit;

namespace PAO.E2ETests;

/// <summary>Runs the three built hosts as processes, as the image does, against the provided services.</summary>
public sealed class StartupSmokeTests : IAsyncLifetime
{
    private readonly Hosts hosts = new();
    private string databaseUrl = string.Empty;

    public async ValueTask InitializeAsync() => databaseUrl = await TestDatabases.CreateEmpty();

    public async ValueTask DisposeAsync() => await TestDatabases.Drop(databaseUrl);

    private Dictionary<string, string> Environment(int http, int metrics)
    {
        var env = TestSettings.Environment(databaseUrl);
        env["HTTP_ADDR"] = $"127.0.0.1:{http}";
        env["METRICS_ADDR"] = $"127.0.0.1:{metrics}";
        return env;
    }

    [Fact]
    public async Task The_migrator_api_and_worker_start_and_answer()
    {
        using var usage = hosts.Start("PAO.Migrator", TestSettings.Environment(databaseUrl));
        await usage.WaitForExitAsync();
        Assert.Equal(2, usage.ExitCode);
        using var migrate = hosts.Start("PAO.Migrator", TestSettings.Environment(databaseUrl), "up");
        await migrate.WaitForExitAsync();
        Assert.Equal(0, migrate.ExitCode);

        var (http, metrics) = (Hosts.FreePort(), Hosts.FreePort());
        using var api = hosts.Start("PAO.Core", Environment(http, metrics));
        Assert.Equal(HttpStatusCode.OK, (await Hosts.Poll($"http://127.0.0.1:{http}/healthz")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await Hosts.Poll($"http://127.0.0.1:{http}/readyz")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await Hosts.Poll($"http://127.0.0.1:{http}/v1/nothing")).StatusCode);
        Assert.Contains("pao_http_requests_total", await (await Hosts.Poll($"http://127.0.0.1:{metrics}/metrics")).Content.ReadAsStringAsync(), StringComparison.Ordinal);
        await Hosts.Stop(api);

        var workerMetrics = Hosts.FreePort();
        using var worker = hosts.Start("PAO.Worker", Environment(Hosts.FreePort(), workerMetrics));
        Assert.Equal(HttpStatusCode.OK, (await Hosts.Poll($"http://127.0.0.1:{workerMetrics}/healthz")).StatusCode);
        await Hosts.Stop(worker);
    }

    [Fact]
    public async Task With_jobs_in_api_the_api_alone_runs_the_background_jobs()
    {
        using var migrate = hosts.Start("PAO.Migrator", TestSettings.Environment(databaseUrl), "up");
        await migrate.WaitForExitAsync();
        Assert.Equal(0, migrate.ExitCode);
        var http = Hosts.FreePort();
        var environment = Environment(http, Hosts.FreePort());
        environment["JOBS_IN_API"] = "true";
        using var api = hosts.Start("PAO.Core", environment);
        Assert.Equal(HttpStatusCode.OK, (await Hosts.Poll($"http://127.0.0.1:{http}/readyz")).StatusCode);
        Assert.True(await hosts.Printed("background jobs: in api"));
        await Hosts.Stop(api);
    }

    [Fact]
    public async Task A_host_with_invalid_configuration_exits_with_an_error()
    {
        var env = TestSettings.Environment(databaseUrl);
        env["JWT_SIGNING_KEY"] = "short";
        using var api = hosts.Start("PAO.Core", env);
        await api.WaitForExitAsync();
        Assert.Equal(1, api.ExitCode);
        Assert.True(await hosts.Printed("JWT_SIGNING_KEY must be 32 bytes"));
    }
}
