# ADR-0049: Inbox of offers and messages, and admin campaigns

- Status: Accepted
- Date: 2026-12-07
- Source: owner requirements (07-redesign-2026-12.md items 18 and 19), phase P32 tasks 4 and 5.

## Context

The customer's bottom menu gets an Inbox (C75) for personal offers and messages from the PAO
team. Event notifications move behind the bell (C21). Admins send these offers and messages
from A16, to one customer, a segment or everyone, with `{first_name}` placeholders, a code per
customer, an optional push and a send time. The PRD lists promo codes as "Later" (C-21), so
there is no promo engine in booking yet.

## Decision

1. Two tables in the Notification area: `notification.inbox_campaigns` (what the admin asked
   for) and `notification.inbox_messages` (one copy per customer, placeholders filled). The
   inbox is separate from `notification.notifications`, so the bell and the Inbox count unread
   entries apart.
2. A campaign is validated in `CampaignRules`. An offer needs a discount (1–90 %, an optional
   cap in paisa). It may give a code prefix (2–8 capitals or digits, default `PAO`) and the days
   it lasts (default 14). A message has none of these. `one` needs a customer; `segment` needs at
   least one rule (service booked, area containing a text, last booking at least N days ago);
   `all` takes no rules.
3. Segments are answered by the Booking contract (`FindCustomers`); one and all come from the
   Customer contract (`SearchCustomers`, active customers only, 500 a page). The Notification
   area never reads another schema.
4. The worker job `notification.send_campaigns` runs every minute and sends up to five due
   campaigns. `(campaign_id, recipient_id)` is unique, so a send cut short is finished by
   the next run without duplicates or a second push.
5. Each offer copy gets its own code, `PREFIX-` plus 8 characters from 32 letters and digits
   without 0/O/1/I. A unique index guards against a clash, which is out of reach at 32^8.
6. Redeeming a code at booking waits for the PRD's promo-code feature (C-21). `used_at` is
   kept for it. Until then, "Use offer" copies the code and opens the services. **Needs the
   owner:** confirm before booking applies discounts.
7. Admin access is the new permission `campaign:manage`, given to super admins and catalog
   managers.

## Consequences

- Customers see offers and messages without the noise of booking events, and the unread dot
  on the Inbox tab counts only these.
- A very large "all" campaign is written in one job run; at today's customer numbers that is
  seconds. A batched send can come later without changing the tables.
