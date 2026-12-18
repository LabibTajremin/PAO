using PAO.Core.Areas.Verification.Repositories;
using PAO.Core.Areas.Verification.Services;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Mediator;

namespace PAO.Core.Areas.Verification.Features.Review.Queries;

/// <summary>listVerificationSections (A17): the waiting work of each section the reviewer holds.</summary>
public sealed record ListVerificationSections(IReadOnlyList<string> Roles, Guid Admin) : IQuery<VerificationSectionsView>;

/// <summary>Answers <see cref="ListVerificationSections"/>; a section with nothing waiting shows zeros.</summary>
public sealed class ListVerificationSectionsHandler(ReviewQueueRepository repository, ReviewScope scope, VerificationStates states, VerificationPeers peers)
    : IRequestHandler<ListVerificationSections, VerificationSectionsView>
{
    /// <inheritdoc />
    public async Task<VerificationSectionsView> Handle(ListVerificationSections request, CancellationToken cancellationToken)
    {
        var sections = await scope.Sections(request.Roles, cancellationToken);
        var rows = (await repository.Sections(sections, request.Admin, states.Now, cancellationToken)).ToDictionary(r => r.ItemType);
        var reviewers = await scope.Reviewers(await peers.Admins(cancellationToken), cancellationToken);
        return new VerificationSectionsView
        {
            Items = [.. sections.Select(t => (rows.TryGetValue(t, out var r)
                ? new VerificationSectionView { ItemType = t, Pending = r.Pending, Unclaimed = r.Unclaimed, OldestSubmittedAt = VerificationMappingProfile.Iso(r.Oldest) }
                : new VerificationSectionView { ItemType = t, Pending = 0, Unclaimed = 0 }) with { Reviewers = [.. reviewers[t]] })],
        };
    }
}
