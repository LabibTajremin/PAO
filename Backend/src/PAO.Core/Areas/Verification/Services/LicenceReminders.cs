using PAO.Core.Areas.Verification.Repositories;
using PAO.Lib.Areas.Verification;
using PAO.Lib.Events;

namespace PAO.Core.Areas.Verification.Services;

/// <summary>Reminds partners 30, 7 and 1 days before a licence ends, then weekly once it has (ADR-0050).</summary>
public sealed class LicenceReminders(LicenceRepository repository, Licences licences, VerificationPeers peers, VerificationStateRepository events)
{
    /// <summary>Days before the end when a reminder goes out, largest first.</summary>
    public static readonly IReadOnlyList<int> Thresholds = [30, 7, 1];

    /// <summary>How often an expired licence is mentioned again.</summary>
    public const int RepeatDays = 7;

    /// <summary>Sends the reminders that are due; returns how many.</summary>
    public async Task<int> Remind(CancellationToken cancellationToken)
    {
        var today = licences.Today;
        var due = await repository.EndingBy(today.AddDays(Thresholds[0]), cancellationToken);
        if (due.Count == 0)
        {
            return 0;
        }
        var names = (await peers.Services(cancellationToken)).ToDictionary(s => s.Id, s => s.Name);
        var sent = new List<(Guid, IDomainEvent)>();
        foreach (var l in due.Where(l => names.ContainsKey(l.ServiceId)))
        {
            var name = names[l.ServiceId];
            var left = l.ExpiresOn!.Value.DayNumber - today.DayNumber;
            if (left < 0)
            {
                // 0 marks the first expiry notice; after it the notice repeats every week.
                if (l.RemindedDays == 0 && l.RemindedOn > today.AddDays(-RepeatDays))
                {
                    continue;
                }
                sent.Add((l.ProviderId, new LicenceExpired { ProviderId = l.ProviderId, ServiceEn = name.En, ServiceBn = name.Bn }));
                await repository.MarkReminded(l, 0, today, cancellationToken);
                continue;
            }
            var threshold = Thresholds.Last(t => t >= left);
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
