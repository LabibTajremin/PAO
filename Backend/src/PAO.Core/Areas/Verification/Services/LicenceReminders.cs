using PAO.Core.Areas.Verification.Repositories;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Events;

namespace PAO.Core.Areas.Verification.Services;

/// <summary>
/// Reminds partners on the days before a licence ends that the admin picked (30, 7 and 1 at
/// first), then every few days once it has (weekly at first) (ADR-0050).
/// </summary>
public sealed class LicenceReminders(LicenceRepository repository, Licences licences, VerificationPeers peers, VerificationStateRepository events)
{
    /// <summary>Sends the reminders that are due; returns how many.</summary>
    public async Task<int> Remind(CancellationToken cancellationToken)
    {
        var today = licences.Today;
        var rules = await peers.Settings(cancellationToken);
        var thresholds = rules.LicenceReminderDays;
        var due = await repository.EndingBy(today.AddDays(thresholds[0]), cancellationToken);
        if (due.Count == 0)
        {
            return 0;
        }
        var names = (await peers.Services(cancellationToken)).ToDictionary(s => s.Id, s => s.Name);
        // A type that stopped asking for an end date keeps the old date but no longer lapses.
        var dated = (await peers.LicenceTypes(cancellationToken)).Values.Where(t => t.AsksExpiry).Select(t => t.Id).ToHashSet();
        var sent = new List<(Guid, IDomainEvent)>();
        foreach (var l in due.Where(l => names.ContainsKey(l.ServiceId) && dated.Contains(l.LicenceTypeId)))
        {
            var name = names[l.ServiceId];
            var left = l.ExpiresOn!.Value.DayNumber - today.DayNumber;
            if (left < 0)
            {
                // 0 marks the first expiry notice; after it the notice repeats every few days.
                if (l.RemindedDays == 0 && l.RemindedOn > today.AddDays(-rules.LicenceRepeatDays))
                {
                    continue;
                }
                sent.Add((l.ProviderId, new LicenceExpired { ProviderId = l.ProviderId, ServiceEn = name.En, ServiceBn = name.Bn }));
                await repository.MarkReminded(l, 0, today, cancellationToken);
                continue;
            }
            var threshold = thresholds.Last(t => t >= left);
            if (l.RemindedDays is { } last && last <= threshold)
            {
                continue;
            }
            sent.Add((l.ProviderId, new LicenceExpiring { ProviderId = l.ProviderId, ServiceEn = name.En, ServiceBn = name.Bn, DaysLeft = Math.Max(left, 1) }));
            await repository.MarkReminded(l, threshold, today, cancellationToken);
        }
        await events.WriteEvents(sent, cancellationToken);
        return sent.Count;
    }
}
