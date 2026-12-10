# Jobs

Every `IScheduledJob`, its schedule and effect. Areas add theirs as they are ported
(02-architecture §9). Back to [Operations](README.md).

| Job class | Name | Schedule | Effect |
|---|---|---|---|
| `MediaOrphanPurgeJob` | `media.purge_orphans` | daily 03:30 Asia/Dhaka | deletes uploads never attached to a record within 24 hours (500 per run) |
| `MerchantPresenceReapJob` | `provider.reap_lost_presence` | every minute | merchants whose 90 s heartbeat lapsed go offline with `ProviderWentOffline{reason: heartbeat_lost}` |
| `CampaignJob` | `notification.send_campaigns` | every minute | sends up to five due campaigns (A16, ADR-0049); a send cut short finishes on the next run |
| `BookingExpiryJob` | `booking.expire_requests` | every 15 s | requests past their accept deadline time out with `booking.BookingTimedOut` (D12); a missed run catches up on the next |
| `MaterialiseDeliveriesJob` | `booking.materialise_deliveries` | every 5 minutes | scheduled-delivery dates past their cutoff become accepted bookings with `booking.DeliveryBooked` (tomorrow's reminders); a missed run catches up while the window is ahead (ADR-0041) |
| `MediatorJob` | — | base class | runs one mediator request in a fresh scope; the three verification jobs below use it |
| `ExpireDocumentsJob` | `verification.expire_documents` | daily 02:00 Asia/Dhaka | expires approved documents past their date; levels drop |
| `LicenceRemindersJob` | `verification.licence_reminders` | daily 09:15 Asia/Dhaka | licence reminders 30, 7 and 1 days before the end, then weekly once expired (ADR-0050) |
| `ExpiryRemindersJob` | `verification.expiry_reminders` | daily 09:00 Asia/Dhaka | 30, 7 and 1 day reminders, each once |
| `PurgeClosedAccountsJob` | `verification.purge_closed` | daily 03:45 Asia/Dhaka | purges closed accounts after the retention period (ADR-0023), 500 per run |
| `OutboxPurgeJob` | `outbox.purge_published` | daily 03:00 Asia/Dhaka | deletes outbox events delivered more than `Jobs:OutboxRetentionDays` (7) ago |

The outbox relay is not a job: `WorkerLoop` runs it every `Jobs:OutboxRelayIntervalMs` (250 ms).

All of them run in the worker, or in the API when `JOBS_IN_API=true`
([Operations](README.md#where-the-background-jobs-run)). A daily run that falls while that
process is down (for example a free instance asleep) is skipped, not replayed: the next
run of the purges and of the document expiry picks up what is due, but the expiry
reminders of the missed day are not sent, as each looks one day ahead. The 15 s and
one-minute sweeps catch up at their next run.
