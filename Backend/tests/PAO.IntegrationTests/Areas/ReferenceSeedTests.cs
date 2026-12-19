using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using PAO.Core.Areas.Catalog.Services;
using PAO.Core.Platform;
using PAO.Infrastructure.Hosting;
using PAO.Lib.Areas.Catalog;
using PAO.Migrator;

namespace PAO.IntegrationTests.Areas;

/// <summary>ADR-0056: the reference seed stores paintings as icons, runs once per change and keeps admin work.</summary>
public sealed class ReferenceSeedTests(MigratedDatabase database) : IClassFixture<MigratedDatabase>
{
    private static readonly Guid Plumber = SeedIds.For("service", "plumber");
    private static readonly Guid Electrician = SeedIds.For("service", "electrician");
    private static readonly Guid FanInstall = SeedIds.For("sub-service", "fan-install");

    private async Task<object?> Scalar(string sql, params object[] values)
    {
        await using var source = NpgsqlDataSource.Create(PAO.EF.Connection.PostgresUrl.ToConnectionString(database.Url));
        await using var command = source.CreateCommand(sql);
        foreach (var value in values)
        {
            command.Parameters.Add(new NpgsqlParameter { Value = value });
        }
        return await command.ExecuteScalarAsync();
    }

    [Fact]
    public async Task Seeds_paintings_as_stored_icons_once_per_change_and_keeps_what_an_admin_changed()
    {
        using var host = SeedCommand.BuildHost(Hosts.Paths, Hosts.Environment(database.Url));
        var first = await ReferenceSeed.Run(host.Services, Hosts.Paths, onlyWhenChanged: true, CancellationToken.None);
        Assert.True(first.Ran);
        Assert.True(first.ArtworkSlots > 0);
        var address = host.Services.GetRequiredService<IconAddress>();
        var icon = (string)(await Scalar("SELECT icon_url FROM catalog.services WHERE id = $1", Plumber))!;
        Assert.True(address.IsStoredOrAbsent(icon));
        Assert.EndsWith(".webp", icon, StringComparison.Ordinal);
        Assert.Equal("plumbing", await Scalar("SELECT icon_key FROM catalog.services WHERE id = $1", Plumber));
        Assert.Equal(ReferenceSeed.Fingerprint(Hosts.Paths), await Scalar("SELECT fingerprint FROM catalog.seed_state"));

        Assert.False((await ReferenceSeed.Run(host.Services, Hosts.Paths, onlyWhenChanged: true, CancellationToken.None)).Ran);

        // An admin renames the plumber, replaces the fan job's price and changes nothing else.
        await Scalar("UPDATE catalog.services SET name_en = 'Pipe fixer', updated_at = now() + interval '1 minute' WHERE id = $1", Plumber);
        await Scalar("UPDATE catalog.services SET name_en = 'Stale', updated_at = updated_at - interval '1 minute' WHERE id = $1", Electrician);
        await Scalar("""
            WITH p AS (INSERT INTO catalog.price_versions (id, sub_service_id, amount_paisa, effective_from, created_by)
                VALUES (gen_random_uuid(), $1, 99900, now(), gen_random_uuid()) RETURNING id)
            UPDATE catalog.sub_services SET current_price_version_id = (SELECT id FROM p) WHERE id = $1
            """, FanInstall);

        Assert.True((await ReferenceSeed.Run(host.Services, Hosts.Paths, onlyWhenChanged: false, CancellationToken.None)).Ran);
        Assert.Equal("Pipe fixer", await Scalar("SELECT name_en FROM catalog.services WHERE id = $1", Plumber));
        Assert.Equal("Electrician", await Scalar("SELECT name_en FROM catalog.services WHERE id = $1", Electrician));
        Assert.Equal(99900L, await Scalar("""
            SELECT v.amount_paisa FROM catalog.sub_services s JOIN catalog.price_versions v ON v.id = s.current_price_version_id WHERE s.id = $1
            """, FanInstall));
    }

    [Fact]
    public void The_fingerprint_follows_the_seed_files()
    {
        var home = Directory.CreateTempSubdirectory("pao-seed-").FullName;
        var seed = Path.Combine(home, "database", "seed");
        Directory.CreateDirectory(Path.Combine(seed, "services"));
        Directory.CreateDirectory(Path.Combine(seed, "artwork"));
        File.WriteAllText(Path.Combine(seed, "catalog.yaml"), "categories: []");
        var paths = new PaoPaths(home, home);
        var empty = ReferenceSeed.Fingerprint(paths);
        Assert.Equal(empty, ReferenceSeed.Fingerprint(paths));
        File.WriteAllBytes(Path.Combine(seed, "services", "tap.webp"), [1, 2, 3]);
        Assert.NotEqual(empty, ReferenceSeed.Fingerprint(paths));
        Directory.Delete(home, recursive: true);
    }
}
