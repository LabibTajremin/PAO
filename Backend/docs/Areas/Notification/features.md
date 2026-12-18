# Notification area — features

One entry per feature folder (`Features/<Feature>/Commands|Queries/`): the use case, its
request, validator and handler. Overview: [overview.md](overview.md).

| Feature | Use case | Kind | Notes |
|---|---|---|---|
| `Inbox` | `ListNotifications` | query | newest first, cursor pages (E7), unread count |
| `Inbox` | `MarkNotificationRead`, `MarkAllNotificationsRead` | command | per recipient and app; another's notification is 404 |
| `Inbox` | `ListInbox`, `MarkInboxRead` | query, command | the customer's offers and messages (C75); `kind` filter, cursor pages, unread count; another's entry is 404 |
| `Campaigns` | `CreateCampaign`, `UpdateCampaign`, `DeleteCampaign`, `ListCampaigns`, `PreviewCampaign`, `SendDueCampaigns` | command, command, command, query, query, command | A16: validate and schedule or keep as draft; change or delete while unsent; newest 50; audience count and a sample copy; the worker sends due ones (ADR-0049) |
| `Devices` | `RegisterDevice` | command | a token moves to whoever registered it last |
