using PAO.Core.Areas.Notification.Services;
using PAO.Core.Areas.Notification.Services.Shared;
using PAO.Infrastructure.Events;

namespace PAO.Core.Registration;

/// <summary>The Notification area's handlers, validators, services and shared contract.</summary>
public static class NotificationAreaRegistration
{
    /// <summary>
    /// Adds the Notification area: the sender, the peers it reads,
    /// the event subscribers and its `INotificationSharedService`. Handlers are found by the
    /// mediator's assembly scan; push and SMS adapters are platform services.
    /// </summary>
    public static IServiceCollection AddNotificationArea(this IServiceCollection services) => services
        .AddSingleton<IEventSubscriptions, NotificationEventSubscriptions>()
        .AddScoped<NotificationSender>()
        .AddScoped<CampaignSender>()
        .AddScoped<NotificationPeers>()
        .AddScoped<NotificationEventNotes>()
        .AddScoped<INotificationSharedService, NotificationSharedService>();
}
