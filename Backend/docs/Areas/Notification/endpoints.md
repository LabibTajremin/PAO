# Notification area — endpoints

One entry per controller and its operations, with the authorisation attribute that matches
each operation's `x-permission` (see [authorisation](../../Architecture/authorization.md)).

Errors: `NotificationErrorMap` maps `notification.not_found` to 404. [API index](../../Api/README.md).

## NotificationControllers

`CustomerNotificationsController` (`/v1/customer`, app `customer`) and `MerchantNotificationsController` (`/v1/provider`, app `partner`):

| Operation | Route | Attribute |
|---|---|---|
| listCustomerNotifications, listProviderNotifications | `GET .../notifications?cursor&limit` | `[AllUserType(Permission = "notification:read:own")]` |
| markAll...NotificationsRead | `POST .../notifications/read-all` (204) | `[AllUserType(Permission = "notification:read:own")]` |
| mark...NotificationRead | `POST .../notifications/{notificationId}/read` (204) | `[AllUserType(Permission = "notification:read:own")]` |
| register...DeviceToken | `PUT .../device-token` (204) | `[AllUserType(Permission = "device:register")]` |

## InboxControllers

`CustomerInboxController` (`/v1/customer/inbox`, C75) and `AdminCampaignsController` (`/v1/admin/campaigns`, A16, ADR-0049). `notification.invalid` maps to 422, `notification.campaign_sent` to 409 `CAMPAIGN_SENT`.

| Operation | Route | Attribute |
|---|---|---|
| listCustomerInbox | `GET /v1/customer/inbox?kind&cursor&limit` | `[AllUserType(Permission = "notification:read:own")]` |
| markCustomerInboxRead | `POST /v1/customer/inbox/{messageId}/read` (204) | `[AllUserType(Permission = "notification:read:own")]` |
| listCampaigns | `GET /v1/admin/campaigns` | `[Admin(Permission = "campaign:manage")]` |
| createCampaign | `POST /v1/admin/campaigns` (201) | `[Admin(Permission = "campaign:manage")]` |
| previewCampaign | `POST /v1/admin/campaigns/preview` | `[Admin(Permission = "campaign:manage")]` |
| updateCampaign | `PUT /v1/admin/campaigns/{campaignId}` | `[Admin(Permission = "campaign:manage")]` |
| deleteCampaign | `DELETE /v1/admin/campaigns/{campaignId}` (204) | `[Admin(Permission = "campaign:manage")]` |
