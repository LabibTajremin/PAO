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
    /// <summary>Every type, by English name.</summary>
    public async Task<IReadOnlyList<LicenceTypeView>> List(CancellationToken cancellationToken) =>
        mapper.MapAll<LicenceTypeRecord, LicenceTypeView>(
            await db.Set<LicenceTypeRecord>().AsNoTracking().OrderBy(t => t.NameEn).ToListAsync(cancellationToken));

    /// <summary>Reports whether the type exists.</summary>
    public Task<bool> Exists(Guid id, CancellationToken cancellationToken) =>
        db.Set<LicenceTypeRecord>().AnyAsync(t => t.Id == id, cancellationToken);

    /// <summary>Creates or updates a type.</summary>
    public Task Save(LicenceTypeView t, CancellationToken cancellationToken) => db.Database.ExecuteSqlAsync($"""
        INSERT INTO catalog.licence_types (id, name_en, name_bn, active, created_at, updated_at)
        VALUES ({t.Id}, {t.Name.En}, {t.Name.Bn}, {t.Active}, {clock.Now}, {clock.Now})
        ON CONFLICT (id) DO UPDATE SET name_en = excluded.name_en, name_bn = excluded.name_bn,
            active = excluded.active, updated_at = excluded.updated_at
        """, cancellationToken);
}
