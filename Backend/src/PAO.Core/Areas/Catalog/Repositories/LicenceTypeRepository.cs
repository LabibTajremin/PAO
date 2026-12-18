using Microsoft.EntityFrameworkCore;
using PAO.EF;
using PAO.EF.Catalog;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mapping;

namespace PAO.Core.Areas.Catalog.Repositories;

/// <summary>Reads and writes `catalog.licence_types`.</summary>
public sealed class LicenceTypeRepository(PaoDbContext db, IMapper mapper, IClock clock)
{
    /// <summary>Every type, by English name, with the services that ask for it.</summary>
    public async Task<IReadOnlyList<LicenceTypeView>> List(CancellationToken cancellationToken)
    {
        var types = mapper.MapAll<LicenceTypeRecord, LicenceTypeView>(
            await db.Set<LicenceTypeRecord>().AsNoTracking().OrderBy(t => t.NameEn).ToListAsync(cancellationToken));
        var uses = (await db.Set<ServiceRecord>().AsNoTracking()
                .Where(s => s.LicenceTypeId != null && s.LicenceRequirement != LicenceRequirements.Off)
                .OrderBy(s => s.NameEn)
                .Select(s => new { TypeId = s.LicenceTypeId!.Value, s.Id, s.NameEn, s.NameBn, s.LicenceRequirement })
                .ToListAsync(cancellationToken))
            .ToLookup(s => s.TypeId, s => new LicenceTypeUse
            {
                ServiceId = s.Id,
                Name = new() { En = s.NameEn, Bn = s.NameBn },
                Requirement = s.LicenceRequirement,
            });
        return [.. types.Select(t => t with { UsedBy = [.. uses[t.Id]] })];
    }

    /// <summary>Reports whether the type exists.</summary>
    public Task<bool> Exists(Guid id, CancellationToken cancellationToken) =>
        db.Set<LicenceTypeRecord>().AnyAsync(t => t.Id == id, cancellationToken);

    /// <summary>Creates or updates a type.</summary>
    public Task Save(LicenceTypeView t, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO catalog.licence_types (id, name_en, name_bn, active, issued_by_en, issued_by_bn, asks_number, asks_expiry, created_at, updated_at)
        VALUES ({t.Id}, {t.Name.En}, {t.Name.Bn}, {t.Active}, {t.IssuedBy?.En}, {t.IssuedBy?.Bn}, {t.AsksNumber}, {t.AsksExpiry}, {clock.Now}, {clock.Now})
        ON CONFLICT (id) DO UPDATE SET name_en = excluded.name_en, name_bn = excluded.name_bn,
            active = excluded.active, issued_by_en = excluded.issued_by_en, issued_by_bn = excluded.issued_by_bn,
            asks_number = excluded.asks_number, asks_expiry = excluded.asks_expiry, updated_at = excluded.updated_at
        """, cancellationToken);
}
