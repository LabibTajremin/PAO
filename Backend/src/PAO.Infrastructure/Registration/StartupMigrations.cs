using Microsoft.Extensions.Logging;
using Npgsql;
using PAO.Infrastructure.Data.Migrations;

namespace PAO.Infrastructure.Registration;

/// <summary>
/// `migrate up` inside the API's start, for hosts that cannot run a release step before a
/// deploy (Render's free plan). The migrator takes the same advisory lock as `migrate up`, so
/// two instances starting together apply each script once.
/// </summary>
public static class StartupMigrations
{
    /// <summary>Applies every pending script in `migrationsDirectory`.</summary>
    public static async Task Run(NpgsqlDataSource dataSource, string migrationsDirectory, ILogger logger, CancellationToken cancellationToken)
    {
        var files = new MigrationFiles(migrationsDirectory);
        await new GooseMigrator(dataSource, files.Load, files.ReadModuleLists().Modules).Up(cancellationToken);
        logger.LogInformation("database migrations applied at start (MIGRATE_ON_START=true)");
    }
}
