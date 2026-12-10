using PAO.Infrastructure.Rbac;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Verification.Services;

/// <summary>The verification sections a reviewer's roles open (ADR-0047).</summary>
public sealed class ReviewScope(RbacChecker rbac)
{
    /// <summary>The sections `roles` open, in item display order.</summary>
    public async Task<IReadOnlyList<string>> Sections(IReadOnlyCollection<string> roles, CancellationToken cancellationToken) =>
        ReviewSections.Of((await rbac.GrantsOf(roles, cancellationToken)).Permissions);

    /// <summary>The sections `roles` open; `verification.out_of_section` unless `itemType` is one of them.</summary>
    public async Task<IReadOnlyList<string>> Require(IReadOnlyCollection<string> roles, string itemType, CancellationToken cancellationToken)
    {
        var sections = await Sections(roles, cancellationToken);
        return sections.Contains(itemType) ? sections : throw new DomainException(VerificationReasons.OutOfSection);
    }
}
