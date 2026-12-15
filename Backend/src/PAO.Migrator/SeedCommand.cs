using System.Collections;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using PAO.Core;
using PAO.Core.Areas.Customer.Features.Places.Commands;
using PAO.Core.Areas.Identity.Features.AdminUsers.Commands;
using PAO.Core.Platform;
using PAO.Core.Registration;
using PAO.Infrastructure.Configuration;
using PAO.Infrastructure.Hosting;
using PAO.Infrastructure.Registration;
using PAO.Infrastructure.Storage;
using PAO.Lib.Mediator;

namespace PAO.Migrator;

/// <summary>
/// `migrate seed`: loads `database/seed/` idempotently through the areas that own the
/// data: the catalog, its paintings and the artwork (<see cref="ReferenceSeed"/>), the sample places outside production and, outside production and only with
/// SEED_ADMIN_PASSWORD set, the demo admins through Identity.
/// </summary>
public static class SeedCommand
{
    /// <summary>The seed file under the backend home.</summary>
    public static string CatalogFile(PaoPaths paths) => ReferenceSeed.CatalogFile(paths);

    /// <summary>The few Dhaka places dev and e2e search (ADR-0042).</summary>
    public static string PlacesSample(PaoPaths paths) => Path.Combine(paths.Home, "database", "seed", "places-sample.geojsonseq");

    /// <summary>A host with every area, configured from `environment`, for the seed commands.</summary>
    public static IHost BuildHost(PaoPaths paths, IDictionary environment)
    {
        var builder = Host.CreateApplicationBuilder(new HostApplicationBuilderSettings { ContentRootPath = paths.BaseDirectory });
        var settings = builder.AddPaoSettings(paths, environment, "migrate");
        settings.Logging.WriteFiles = false;
        builder.Services
            .AddBuiltInServices(settings)
            .AddCustomServices(settings, typeof(ApiHost).Assembly)
            .AddDatabase(settings)
            .AddRepositories()
            .AddAreas();
        return builder.Build();
    }

    /// <summary>Seeds with the configuration of `environment`; returns the exit code.</summary>
    public static async Task<int> Run(PaoPaths paths, IDictionary environment, TextWriter output)
    {
        using var host = BuildHost(paths, environment);
        var (_, admins) = SeedFile.Parse(await File.ReadAllTextAsync(CatalogFile(paths)));
        // The migrator runs before the API, so the public bucket may not exist yet; hosted stores
        // refuse the encryption and policy calls, which only warns, as at API start.
        await PlatformStartup.PrepareStorage(host.Services.GetRequiredService<ObjectStore>(), host.Services.GetRequiredService<PaoSettings>().Storage,
            host.Services.GetRequiredService<ILoggerFactory>().CreateLogger(typeof(SeedCommand)), CancellationToken.None);
        // The command always reseeds, so an operator can reload the files without changing them.
        var seeded = await ReferenceSeed.Run(host.Services, paths, onlyWhenChanged: false, CancellationToken.None);
        await output.WriteLineAsync($"migrate seed: {seeded.Categories} categories");
        await output.WriteLineAsync($"migrate seed: {seeded.ArtworkSlots} artwork slots");
        var app = host.Services.GetRequiredService<PaoSettings>().App;
        if (app.Environment != AppEnvironments.Prod)
        {
            // Dev and e2e get a handful of Dhaka places; production imports the real extract.
            await using var scope = host.Services.CreateAsyncScope();
            var places = await scope.ServiceProvider.GetRequiredService<IMediator>().Send(new ImportPlaces(File.ReadLines(PlacesSample(paths)), KeepExisting: true));
            await output.WriteLineAsync($"migrate seed: {places} places");
        }
        if (app.Environment == AppEnvironments.Prod || app.SeedAdminPassword.Length == 0)
        {
            return 0;
        }
        foreach (var admin in admins)
        {
            // One scope per admin: each is its own command, ensured one by one.
            await using var scope = host.Services.CreateAsyncScope();
            await scope.ServiceProvider.GetRequiredService<IMediator>()
                .Send(new EnsureSeedAdminCommand(admin.Email, admin.Name, admin.Roles, app.SeedAdminPassword));
        }
        await output.WriteLineAsync($"migrate seed: {admins.Count} admins");
        return 0;
    }
}
