# ADR-0053: Free in-app calls through LiveKit

- Status: Accepted
- Date: 2026-12-08
- Source: owner requirement 24 (07-redesign-2026-12.md), phase P34; screens C68, C74, M40.

## Context

After a provider is chosen, the customer and the provider need to talk, but neither should
see the other's phone number. Calls must be free for both sides. 07 §2 chose WebRTC through a
self-hosted LiveKit server as the cheapest option at scale.

## Decision

1. **One call, one room.** `POST /v1/customer/bookings/{id}/calls` or
   `POST /v1/provider/jobs/{id}/calls` rings the other side while the booking is accepted, on
   the way, arrived or in progress (`CALL_NOT_ALLOWED` before or after). The call is a row of
   `booking.calls`; its LiveKit room is `call-<id>`.
2. **Tokens, never numbers.** The backend signs a LiveKit access token (HS256, `video` grant
   for that room only, 2 hours) for the caller on start and for the callee on answer. The
   token's identity is the account id. Phone numbers stay on the server.
3. **States.** `ringing` → `answered` (the callee answers) → `ended` (either hangs up).
   A ringing call the caller gives up on is `missed`; one the callee refuses is `declined`.
   Moves are guarded in SQL, so two hang-ups count once; a hang-up of a finished call returns it
   unchanged. `GET …/calls` is the booking's call log, newest first.
4. **Ringing.** `booking.CallStarted` goes through the outbox (250 ms relay) to Notification,
   which pushes `call_from_customer` or `call_from_provider` on a new high-importance channel,
   `pao_calls`, with `callId` and the push `title` in the data, so a tap alone opens the
   incoming-call screen (M40, `/calls/:id?caller=`). The joined call comes back as
   `{details, url, token}`: the Dart client's `copyWith` already uses the name `call`.
   `booking.CallMissed` sends `missed_call_from_*` on `pao_bookings`.
5. **Configuration.** `LIVEKIT_URL`, `LIVEKIT_API_KEY` and `LIVEKIT_API_SECRET` (`Calls:*`).
   Development uses `livekit-server --dev` (in the compose stack) and its public `devkey` /
   `secret` pair; staging and prod refuse to start without `wss://` and a 32+ character secret.

6. **Apps.** `pao_core` holds the call client (`CallCubit`, `CallPage`, `CallMedia` over
   `livekit_client`), so both apps share C74 and M40. The call button replaces every dialler;
   the booking and the job list their calls. Android asks for `RECORD_AUDIO` and a full-screen
   intent; iOS for the microphone. When alerts are off or a channel is lowered, the inbox strip
   opens the heads-up guide (C60b, M37).

## Consequences

- One more service to run in production (LiveKit, or LiveKit Cloud with the same variables).
- The call log is kept with the booking and deleted with it.
- The owner can still switch to Agora: only `LiveKitTokens` and the apps' call client change.
