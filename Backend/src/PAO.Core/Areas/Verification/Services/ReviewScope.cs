using PAO.Infrastructure.Rbac;
using PAO.Lib.Areas.Identity;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Errors;

namespace PAO.Core.Areas.Verification.Services;

/// <summary>The verification sections a reviewer's roles open (ADR-0047).</summary>
public sealed class ReviewScope(RbacChecker rbac)
{
    /// <summary>The sections `roles` open, in item display order.</summary>
    public async Task<IReadOnlyList<string>> Sections(IReadOnlyCollection<string> roles, CancellationToken cancellationToken) =>
        ReviewSections.Of((await rbac.GrantsOf(roles, cancellationToken)).Permissions);

    /// <summary>
    /// Who each section is assigned to: the admins among `admins` whose roles open it. Those who
    /// open every section are left out, as they would be named on every card.
    /// </summary>
    public async Task<ILookup<string, SectionReviewer>> Reviewers(IEnumerable<AdminMember> admins, CancellationToken cancellationToken)
    {
        var assigned = new List<(string Section, SectionReviewer Reviewer)>();
        foreach (var admin in admins.OrderBy(a => a.Name, StringComparer.OrdinalIgnoreCase))
        {
            var permissions = (await rbac.GrantsOf(admin.Roles, cancellationToken)).Permissions;
            if (permissions.Contains(ReviewSections.Everything))
            {
                continue;
            }
            assigned.AddRange(ReviewSections.Of(permissions).Select(s => (s, new SectionReviewer { Id = admin.Id, Name = admin.Name })));
        }
        return assigned.ToLookup(a => a.Section, a => a.Reviewer);
    }

    /// <summary>The sections `roles` open; `verification.out_of_section` unless `itemType` is one of them.</summary>
    public async Task<IReadOnlyList<string>> Require(IReadOnlyCollection<string> roles, string itemType, CancellationToken cancellationToken)
    {
        var sections = await Sections(roles, cancellationToken);
        return sections.Contains(itemType) ? sections : throw new DomainException(VerificationReasons.OutOfSection);
    }
}
