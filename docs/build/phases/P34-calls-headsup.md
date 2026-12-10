# P34 — Free in-app calls and heads-up notifications

**Goal:** customers and providers call each other in the app without seeing numbers; notifications pop up.

**Read first:** `07-redesign-2026-12.md` items 24–25; the Figma screens named there.

## Tasks

1. Call token per active booking; WebRTC through LiveKit; call log.
2. Call buttons in chat C68, call screen C74, incoming call M40 (full-screen intent / CallKit).
3. Heads-up check: permission screens C60b and M37; server sends high priority with the channel id.

## Definition of done

The screens match Figma in light/dark × en/bn; tests cover the new code at 100%; `./pao ci` green locally and every PR check green.
