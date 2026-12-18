using FluentValidation;
using PAO.Core.Areas.Catalog.Repositories;
using PAO.Core.Areas.Catalog.Services;
using PAO.Infrastructure.Data;
using PAO.Lib.Areas.Catalog;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Catalog.Features.LicenceTypes;

/// <summary>Lists every licence type (A12 in Figma).</summary>
public sealed record ListLicenceTypes : IQuery<LicenceTypeListView>;

/// <summary>Creates a licence type, or updates the one with `Id`.</summary>
public sealed record SaveLicenceType(Guid? Id, LicenceTypeInput Input) : ICommand<LicenceTypeView>;

/// <summary>Answers <see cref="ListLicenceTypes"/>.</summary>
public sealed class ListLicenceTypesHandler(LicenceTypeRepository types) : IRequestHandler<ListLicenceTypes, LicenceTypeListView>
{
    /// <inheritdoc />
    public async Task<LicenceTypeListView> Handle(ListLicenceTypes request, CancellationToken cancellationToken) =>
        new() { Items = await types.List(cancellationToken) };
}

/// <summary>Both names are needed; an issuer, when given, is named in both languages.</summary>
public sealed class SaveLicenceTypeValidator : AbstractValidator<SaveLicenceType>
{
    /// <summary>Declares the rules.</summary>
    public SaveLicenceTypeValidator()
    {
        RuleFor(r => r.Input.Name).Must(CatalogRules.ValidName).WithMessage(CatalogReasons.Invalid);
        RuleFor(r => r.Input.IssuedBy).Must(i => i is null || ValidIssuer(i)).WithMessage(CatalogReasons.Invalid);
    }

    private static bool ValidIssuer(PAO.Lib.Common.Text issuer) =>
        issuer.En.Trim().Length is > 0 and <= 80 && issuer.Bn.Trim().Length is > 0 and <= 80;
}

/// <summary>Saves the type; an update needs an existing one, and no two types share a name.</summary>
public sealed class SaveLicenceTypeHandler(LicenceTypeRepository types, IIdGenerator ids) : IRequestHandler<SaveLicenceType, LicenceTypeView>
{
    /// <inheritdoc />
    public async Task<LicenceTypeView> Handle(SaveLicenceType request, CancellationToken cancellationToken)
    {
        CatalogChanges.Check(request.Id is not { } id || await types.Exists(id, cancellationToken), CatalogReasons.NotFound);
        var type = new LicenceTypeView
        {
            Id = request.Id ?? ids.NewId(),
            Name = new() { En = request.Input.Name.En.Trim(), Bn = request.Input.Name.Bn.Trim() },
            Active = request.Input.Active ?? true,
            IssuedBy = request.Input.IssuedBy is { } by ? new() { En = by.En.Trim(), Bn = by.Bn.Trim() } : null,
            AsksNumber = request.Input.AsksNumber ?? true,
            AsksExpiry = request.Input.AsksExpiry ?? true,
        };
        // Partners pick a licence by its name, so two types named alike can't be told apart.
        var taken = (await types.List(cancellationToken)).Any(t => t.Id != type.Id && (Same(t.Name.En, type.Name.En) || Same(t.Name.Bn, type.Name.Bn)));
        CatalogChanges.Check(!taken, CatalogReasons.Invalid);
        await types.Save(type, cancellationToken);
        return (await types.List(cancellationToken)).Single(t => t.Id == type.Id);
    }

    private static bool Same(string a, string b) => string.Equals(a.Trim(), b, StringComparison.OrdinalIgnoreCase);
}
