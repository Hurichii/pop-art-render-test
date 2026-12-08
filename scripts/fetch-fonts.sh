#!/bin/sh
# Fetch the three demo fonts at runtime.
#
# The fonts are NOT stored in this repo: the GitHub connector's snapshot
# push only accepts UTF-8 text files, and TTF/OTF files are binary. So the
# workflow (and a local run) downloads them from their canonical public
# sources into styles/pop-art/demo/fonts/ before rendering.
#
# Sources (all SIL Open Font License 1.1; licence texts stay in the repo):
#   Anton Regular        — https://github.com/google/fonts (ofl/anton)
#   Archivo Black Regular — https://github.com/google/fonts (ofl/archivoblack)
#   Noto Sans CJK SC Black — https://github.com/notofonts/noto-cjk
#     (static Black OTF, full Simplified Chinese set — superset of the
#     custom subset the demo used to ship with, same Black weight, so the
#     Chinese lines render identically in weight; glyph coverage is wider)
#
# The script is idempotent: a font already on disk with a plausible size
# is skipped. Any failed download or bad file FAILS LOUDLY (exit 1) —
# the render must never silently run with fallback fonts.
set -e
cd "$(dirname "$0")/.."
FONTDIR="styles/pop-art/demo/fonts"

fetch_one() {
  name="$1"; url="$2"; min_bytes="$3"
  dest="$FONTDIR/$name"
  if [ -f "$dest" ] && [ "$(wc -c < "$dest")" -ge "$min_bytes" ]; then
    echo "font ok (cached): $name ($(wc -c < "$dest") bytes)"
    return 0
  fi
  echo "fetching $name ..."
  curl -fL --retry 2 --max-time 120 -o "$dest.tmp" "$url" || {
    echo "ERROR: download failed for $name from $url" >&2
    rm -f "$dest.tmp"
    exit 1
  }
  size="$(wc -c < "$dest.tmp")"
  if [ "$size" -lt "$min_bytes" ]; then
    echo "ERROR: $name downloaded but only $size bytes (expected >= $min_bytes) — bad download" >&2
    rm -f "$dest.tmp"
    exit 1
  fi
  if command -v file >/dev/null 2>&1; then
    case "$(file -b "$dest.tmp")" in
      *TrueType*|*OpenType*) ;;
      *) echo "ERROR: $name is not a TrueType/OpenType font file: $(file -b "$dest.tmp")" >&2
         rm -f "$dest.tmp"; exit 1 ;;
    esac
  fi
  mv "$dest.tmp" "$dest"
  echo "font ok: $name ($size bytes)"
}

mkdir -p "$FONTDIR"
fetch_one "anton_Anton-Regular.ttf" \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/anton/Anton-Regular.ttf" 50000
fetch_one "archivoblack_ArchivoBlack-Regular.ttf" \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/archivoblack/ArchivoBlack-Regular.ttf" 50000
fetch_one "NotoSansCJKsc-Black.otf" \
  "https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Black.otf" 10000000
echo "all fonts present in $FONTDIR"
