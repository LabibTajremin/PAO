"""Splits the PAO tile into a plain tile and one layer per letter for the app opening (P27).

The layers share the tile's 1024 viewBox, so stacked they draw the exact splash logo and each
letter can settle on its own. The partner set is the app icon's reverse (blue on cream) with
"Partner" under the wordmark, drawn into its tile so the caption never moves while letters pop.
It also writes that splash whole for tools/brand/splash.sh.
Run: python3 -I tools/brand/opening_layers.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "Frontend/packages/pao_ui/assets/brand"
OUT = SRC / "opening"
SPLASH = ROOT / "design/brand/svg/splash-partner.svg"
BLUE, CREAM = "#1E3FAE", "#FBF9F5"
# The owner's Ground, the app's cream: the lighter page cream reads as white on a whole screen.
GROUND = "#F4F1EA"
# "Partner" in Inter Semi Bold, outlined from Figma M01, placed under the wordmark.
CAPTION = (Path(__file__).resolve().parent / "partner_caption.svg").read_text().strip()
HEAD = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'


def layers(partner: bool = False) -> dict[str, str]:
    # The customer splash is the light tile on royal blue in both modes.
    svg = (SRC / "logo-tile-light.svg").read_text()
    if partner:
        svg = svg.replace(f'id="tile" fill="{BLUE}"', f'id="tile" fill="{GROUND}"')
        svg = svg.replace(f'id="wordmark" fill="{CREAM}"', f'id="wordmark" fill="{BLUE}"')
    tile = re.search(r'<path id="tile"[^>]*/>', svg).group(0)
    group = re.search(r'<g id="wordmark"([^>]*)>', svg).group(1)
    caption = f'<g fill="{BLUE}" transform="translate(378 689) scale(3.8046)">{CAPTION}</g>'
    out = {"tile.svg": HEAD + tile + (caption if partner else "") + "</svg>\n"}
    for letter in "PAO":
        path = re.search(rf'<path id="{letter}"[^>]*/>', svg).group(0)
        out[f"{letter}.svg"] = f"{HEAD}<g{group}>{path}</g></svg>\n"
    return out


def write(out: Path, partner: bool) -> dict[str, str]:
    out.mkdir(exist_ok=True)
    for old in out.glob("*.svg"):
        old.unlink()
    files = layers(partner)
    for name, text in files.items():
        (out / name).write_text(text)
    print(f"opening layers: {len(files)} files in {out.relative_to(ROOT)}")
    return files


def main() -> int:
    write(OUT, partner=False)
    files = write(OUT / "partner", partner=True)
    inner = "".join(re.sub(r"^<svg[^>]*>|</svg>\n$", "", files[n]) for n in ("tile.svg", "P.svg", "A.svg", "O.svg"))
    SPLASH.write_text(HEAD + inner + "</svg>\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
