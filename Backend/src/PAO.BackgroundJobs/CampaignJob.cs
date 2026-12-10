using Microsoft.Extensions.DependencyInjection;
using PAO.Infrastructure.Jobs;
using PAO.Lib.Areas.Notification;
using PAO.Lib.Mediator;

namespace PAO.BackgroundJobs;

/// <summary>
/// Sends scheduled offers and messages every minute (A16); a sweep rather than a job per
/// campaign, so one missed while the worker was down goes out on the next run.
/// </summary>
public sealed class CampaignJob(IServiceScopeFactory scopes) : IScheduledJob
{
    /// <inheritdoc />
    public string Name => "notification.send_campaigns";

    /// <inheritdoc />
    public JobSchedule Schedule { get; } = JobSchedule.Every(TimeSpan.FromMinutes(1));

    /// <inheritdoc />
    public async Task Run(CancellationToken cancellationToken)
    {
        await using var scope = scopes.CreateAsyncScope();
        await scope.ServiceProvider.GetRequiredService<IMediator>().Send(new SendDueCampaigns(), cancellationToken);
    }
}
