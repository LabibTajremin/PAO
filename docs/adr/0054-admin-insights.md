# ADR-0054: Admin insights from bookings and online time

- Status: Accepted
- Date: 2026-12-09
- Source: owner request 2026-12-08 (admin insights), screen A18.

## Context

The owner wants one admin page that answers: how many partners each category has, how many
services ran today, how many requests nobody took, how long partners stay online, which hours
are busiest, and where partners are too few for the demand. Presence lives in Redis with a
short expiry, so it cannot answer "how long".

## Decision

1. **Online time in Postgres.** `provider.online_days` keeps seconds per partner per Dhaka day.
   Going online, each heartbeat and going offline add the time since the last beat, capped at
   two heartbeats (30 s), so a dropped app does not count the gap.
2. **Category is the catalog service.** Partners per category are partners offering the
   service; requests and missed requests are bookings created today for it. Missed means
   `timed_out` or `rejected`.
3. **Busy hours** are requests per Dhaka hour today (24 buckets).
4. **Areas.** The top eight request areas of the last seven days, matched to an area point in
   `customer.places`; partners nearby are those whose working radius covers that point. An
   area is *short* when it has more than three requests per nearby partner.
5. **Shape.** `GET /v1/admin/insights` (`dashboard:read`) returns today's totals, the hours,
   services, areas and the top ten partners by online time with their completed jobs. It is
   cached for a minute under `cache:insights`; Admin reads Booking, Merchant, Customer and
   Catalog only through their shared services.

## Consequences

- Online time starts counting from this release; earlier days read as zero.
- An area name with no matching place has no partner count, so it is never marked short.
