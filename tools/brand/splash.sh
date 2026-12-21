#!/usr/bin/env bash
# Writes the native splash of both apps in the colours of each app icon, the same in light and
# dark mode, on Android (before and since Android 12) and iOS: the customer app shows the cream
# PAO wordmark on royal blue (#1E3FAE), the partner app the blue wordmark and "Partner" on cream
# (the owner's Ground, #F4F1EA), as in Figma C01 and M01 (owner choice 2026-12-17).
# The first Flutter frame (PaoSplash.customer / .partner) is the same, so the hand-over doesn't flash.
#   tools/brand/splash.sh
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
svg="$root/design/brand/svg"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# The light tile is royal blue with cream letters, so on the blue background only the
# wordmark shows, at 63% of the tile's width. The Flutter opening draws the same tile
# (PaoSplash.tile), so the hand-over doesn't move. Dark mode shows the same blue splash.
rsvg-convert -w 1024 -h 1024 "$svg/logo-tile-light.svg" -o "$tmp/customer.png"
# Written by opening_layers.py from the partner opening layers.
rsvg-convert -w 1024 -h 1024 "$svg/splash-partner.svg" -o "$tmp/partner.png"

# Tile 240 dp everywhere (a 151 dp wide wordmark); on Android 12+ it sits in a 288 dp
# icon whose middle 192 dp circle is visible, and the wordmark fits inside that circle.
densities=(mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4)

android() { # app folder, splash png, background colour
  local res="$1/android/app/src/main/res" src="$2" bg="$3" d name scale tile icon pad mode
  for d in "${densities[@]}"; do
    IFS=: read -r name scale <<<"$d"
    tile=$(awk "BEGIN{print int(240*$scale)}")
    icon=$(awk "BEGIN{print int(288*$scale)}")
    pad=$(awk "BEGIN{print int(240*$scale)}")
    for mode in "" "-night"; do
      mkdir -p "$res/drawable$mode-$name"
      convert "$src" -resize "${tile}x${tile}" "$res/drawable$mode-$name/splash_tile.png"
      convert "$src" -resize "${pad}x${pad}" -background none -gravity center \
        -extent "${icon}x${icon}" "$res/drawable$mode-$name/splash_icon.png"
    done
  done
  for dir in drawable drawable-v21; do
    cat >"$res/$dir/launch_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tools/brand/splash.sh. -->
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/splash_background" />
    <item>
        <bitmap android:gravity="center" android:src="@drawable/splash_tile" />
    </item>
</layer-list>
XML
  done
  for mode in "" "-night"; do
    mkdir -p "$res/values$mode" "$res/values$mode-v31"
    cat >"$res/values$mode/splash_colors.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="splash_background">$bg</color>
</resources>
XML
    local parent="Theme.Black.NoTitleBar"
    cat >"$res/values$mode-v31/styles.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tools/brand/splash.sh: Android 12+ draws this splash itself. -->
<resources>
    <style name="LaunchTheme" parent="@android:style/$parent">
        <item name="android:windowSplashScreenBackground">@color/splash_background</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/splash_icon</item>
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="@android:style/$parent">
        <item name="android:windowBackground">@color/splash_background</item>
    </style>
</resources>
XML
  done
}

ios() { # app folder, splash png, background as "0xRR 0xGG 0xBB"
  local assets="$1/ios/Runner/Assets.xcassets" src="$2" set color r g b
  read -r r g b <<<"$3"
  set="$assets/LaunchImage.imageset"
  rm -f "$set"/*.png
  for s in 1 2 3; do
    convert "$src" -resize "$((240 * s))x$((240 * s))" "$set/LaunchImage@${s}x.png"
    cp "$set/LaunchImage@${s}x.png" "$set/LaunchImageDark@${s}x.png"
  done
  mv "$set/LaunchImage@1x.png" "$set/LaunchImage.png"
  mv "$set/LaunchImageDark@1x.png" "$set/LaunchImageDark.png"
  cat >"$set/Contents.json" <<'JSON'
{
  "images" : [
    { "filename" : "LaunchImage.png", "idiom" : "universal", "scale" : "1x" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ], "filename" : "LaunchImageDark.png", "idiom" : "universal", "scale" : "1x" },
    { "filename" : "LaunchImage@2x.png", "idiom" : "universal", "scale" : "2x" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ], "filename" : "LaunchImageDark@2x.png", "idiom" : "universal", "scale" : "2x" },
    { "filename" : "LaunchImage@3x.png", "idiom" : "universal", "scale" : "3x" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ], "filename" : "LaunchImageDark@3x.png", "idiom" : "universal", "scale" : "3x" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
  color="$assets/LaunchBackground.colorset"
  mkdir -p "$color"
  cat >"$color/Contents.json" <<JSON
{
  "colors" : [
    { "color" : { "color-space" : "srgb", "components" : { "alpha" : "1.000", "red" : "$r", "green" : "$g", "blue" : "$b" } }, "idiom" : "universal" },
    { "appearances" : [ { "appearance" : "luminosity", "value" : "dark" } ],
      "color" : { "color-space" : "srgb", "components" : { "alpha" : "1.000", "red" : "$r", "green" : "$g", "blue" : "$b" } }, "idiom" : "universal" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
}

android "$root/Frontend/apps/customer" "$tmp/customer.png" '#1E3FAE'
ios "$root/Frontend/apps/customer" "$tmp/customer.png" '0x1E 0x3F 0xAE'
android "$root/Frontend/apps/partner" "$tmp/partner.png" '#F4F1EA'
ios "$root/Frontend/apps/partner" "$tmp/partner.png" '0xF4 0xF1 0xEA'

echo "splash written"
