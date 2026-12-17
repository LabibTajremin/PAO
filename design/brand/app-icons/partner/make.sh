#!/usr/bin/env bash
# Builds the PAO Partner app icons: blue PAO on cream with a "PARTNER" ribbon, the reverse of
# the customer icon, so the two apps never look alike on a phone (owner choice, 2026-12-17).
# Writes the SVG sources and the 1024 px PNGs next to this script. Needs rsvg-convert.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
blue='#1E3FAE' cream='#FBF9F5'

wordmark() { # fill
  cat <<SVG
<g fill="$1" transform="translate(188.6 -113)"><path fill-rule="evenodd" d="M16 404L166.69 404A8 8 0 0 1 172.34 406.34L196.04 430.04A34 34 0 0 1 206 454.08L206 486.72A62 62 0 0 1 144 548.72L138.47 548.72A16 16 0 0 0 127.15 553.41L63.49 617.07A10 10 0 0 1 56.42 620L16 620A16 16 0 0 1 0 604L0 420A16 16 0 0 1 16 404ZM47.28 471.68A31 31 0 1 0 109.28 471.68A31 31 0 1 0 47.28 471.68Z"/><path fill-rule="evenodd" d="M176.99 599.52L270.61 420.4A38 38 0 0 1 337.960 420.4L431.58 599.52A14 14 0 0 1 419.17 620L189.4 620A14 14 0 0 1 176.99 599.52Z"/><path fill-rule="evenodd" d="M422.78 512A112 112 0 1 0 646.78 512A112 112 0 1 0 422.78 512ZM503.78 471.68A31 31 0 1 0 565.78 471.68A31 31 0 1 0 503.78 471.68Z"/></g>
SVG
}

# "PARTNER" in Inter Extra Bold, outlined so the result never depends on installed fonts.
word() { # fill
  cat <<SVG
<g fill="$1" transform="translate(293.9 633.9)"><path d="M0 58.18V0H24.03C28.39 0 32.15 .85 35.31 2.56C38.49 4.24 40.95 6.6 42.67 9.63C44.39 12.64 45.26 16.15 45.26 20.14C45.26 24.16 44.38 27.67 42.61 30.68C40.87 33.67 38.38 35.99 35.14 37.64C31.9 39.29 28.06 40.11 23.61 40.11H8.78V29.03H20.99C23.12 29.03 24.89 28.66 26.31 27.93C27.75 27.19 28.84 26.16 29.57 24.83C30.31 23.48 30.68 21.92 30.68 20.14C30.68 18.34 30.31 16.79 29.57 15.48C28.84 14.16 27.75 13.13 26.31 12.41C24.87 11.7 23.1 11.34 20.99 11.34H14.06V58.18Z"/><path d="M68.94 58.18H53.83L73.46 0H92.18L111.81 58.18H96.7L83.03 14.66H82.58ZM66.92 35.28H98.52V45.97H66.92Z"/><path d="M129.28 58.18V0H153.31C157.67 0 161.43 .79 164.59 2.36C167.77 3.91 170.22 6.15 171.95 9.06C173.67 11.96 174.53 15.4 174.53 19.38C174.53 23.41 173.65 26.84 171.89 29.66C170.13 32.46 167.63 34.6 164.39 36.08C161.15 37.54 157.32 38.27 152.88 38.27H137.68V27.19H150.27C152.39 27.19 154.16 26.91 155.58 26.36C157.02 25.8 158.11 24.94 158.85 23.81C159.59 22.65 159.96 21.17 159.96 19.38C159.96 17.58 159.59 16.09 158.85 14.91C158.11 13.72 157.02 12.83 155.58 12.24C154.14 11.64 152.37 11.34 150.27 11.34H143.34V58.18ZM162.03 31.59L176.52 58.18H161.18L146.97 31.59Z"/><path d="M191.54 11.42V0H240.72V11.42H223.07V58.18H209.21V11.42Z"/><path d="M308.3 0V58.18H296.37L273.22 24.6H272.85V58.18H258.78V0H270.89L293.78 33.52H294.27V0Z"/><path d="M328.34 58.18V0H368.91V11.42H342.41V23.35H366.84V34.8H342.41V46.76H368.91V58.18Z"/><path d="M388.92 58.18V0H412.95C417.31 0 421.07 .79 424.23 2.36C427.41 3.91 429.87 6.15 431.59 9.06C433.31 11.96 434.17 15.4 434.17 19.38C434.17 23.41 433.29 26.84 431.53 29.66C429.77 32.46 427.27 34.6 424.03 36.08C420.79 37.54 416.96 38.27 412.53 38.27H397.33V27.19H409.91C412.03 27.19 413.81 26.91 415.23 26.36C416.67 25.8 417.75 24.94 418.49 23.81C419.23 22.65 419.6 21.17 419.6 19.38C419.6 17.58 419.23 16.09 418.49 14.91C417.75 13.72 416.67 12.83 415.23 12.24C413.79 11.64 412.02 11.34 409.91 11.34H402.98V58.18ZM421.67 31.59L436.16 58.18H420.82L406.62 31.59Z"/></g>
SVG
}

ribbon() { echo "<rect x=\"232\" y=\"593\" width=\"560\" height=\"140\" rx=\"70\" fill=\"$1\"/>"; }

# mark: ink, background ('' for transparent), word ink ('hole' cuts it out of the ribbon), scale
mark() {
  local ink=$1 bg=$2 wink=$3 s=$4 inner
  if [ "$wink" = hole ]; then
    inner="<mask id=\"m\"><rect width=\"1024\" height=\"1024\" fill=\"#fff\"/>$(word '#000')</mask>$(wordmark "$ink")<g mask=\"url(#m)\">$(ribbon "$ink")</g>"
  else
    inner="$(wordmark "$ink")$(ribbon "$ink")$(word "$wink")"
  fi
  local t; t=$(awk -v s="$s" 'BEGIN{printf "translate(%.2f %.2f) scale(%s)", 512*(1-s), 512*(1-s), s}')
  echo "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 1024 1024\" width=\"1024\" height=\"1024\"><title>PAO Partner</title>"
  [ -n "$bg" ] && echo "<rect width=\"1024\" height=\"1024\" fill=\"$bg\"/>"
  echo "<g transform=\"$t\">$inner</g></svg>"
}

build() { # name, mark args...
  local name=$1; shift
  mark "$@" >"$here/$name.svg"
  rsvg-convert -w 1024 -h 1024 "$here/$name.svg" -o "$here/$name.png"
}

build icon-light-1024 "$blue" "$cream" "$cream" 1
build icon-legacy-1024 "$blue" "$cream" "$cream" 1
build icon-dark-1024 "$cream" '' hole 1
build icon-tinted-1024 '#FFFFFF' '#000000' '#000000' 1
# Android adaptive layers: the mark must sit inside the 66 dp safe circle of the 108 dp layer.
build ic_launcher_foreground "$blue" '' "$cream" 0.78
build ic_launcher_monochrome '#FFFFFF' '' hole 0.78
