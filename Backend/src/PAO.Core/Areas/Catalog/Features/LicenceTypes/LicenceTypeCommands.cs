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

/// <summary>Both names are needed.</summary>
public sealed class SaveLicenceTypeValidator : AbstractValidator<SaveLicenceType>
{
    /// <summary>Declares the rules.</summary>
    public SaveLicenceTypeValidator() =>
        RuleFor(r => r.Input.Name).Must(CatalogRules.ValidName).WithMessage(CatalogReasons.Invalid);
}

/// <summary>Saves the type; an update needs an existing one.</summary>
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
        };
        await types.Save(type, cancellationToken);
        return type;
    }
}
