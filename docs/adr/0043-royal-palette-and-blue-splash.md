# ADR-0043: Royal blue palette and solid blue splash

- Status: Accepted
- Date: 2026-12-07
- Source: owner redesign in Figma (07-redesign-2026-12.md items 1–5), phase P29.
- Supersedes: the default accent and the light base colours of ADR-0038; the splash of P21.

## Context

The owner redesigned the apps in Figma and chose a brighter royal blue, a lighter warm
ground, a blue logo and a full-screen blue loading screen ("Option A"). The apps must match
the Figma file.

## Decision

1. **Accent.** `AccentPreset.royal` (tint `#EFF2FC`, soft `#D3DCF7`, primary `#1E3FAE`,
   strong `#17328C`, deep `#0F2160`) is the first preset and the default of every theme. The
   other presets stay selectable; Navy is kept.
2. **Base (light).** Canvas `#FBF9F5`, field `#F4F1EA`, border `#E9E4D8`, text `#15171C`,
   `#545964` and `#676C76`. Dark values are unchanged. Tertiary text is darker than the Figma
   draft (`#6E737D`) so it passes WCAG AA on the field colour; Figma was updated to match.
3. **Logo.** The wordmark is royal blue on light and cream (`#FBF9F5`) on blue; its dots stay
   cut-outs, so they always show the colour behind them. The tile is blue with cream letters.
4. **App icon.** The cream wordmark on royal blue (Android adaptive background `#1E3FAE`);
   the partner app keeps its tool badge.
5. **Splash.** Solid `#1E3FAE` in light and dark mode with the cream wordmark in the middle,
   240 dp tile on every platform. The Flutter opening (`PaoOpening`) draws the same tile on
   the same blue, so the hand-over shows no jump or flash.

## Consequences

- Golden images of `pao_ui` were regenerated.
- `tools/brand/*.sh` and `tools/brand/opening_layers.py` regenerate every asset from
  `design/brand/svg`.
