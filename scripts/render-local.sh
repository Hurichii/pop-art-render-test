#!/bin/sh
# Same render the GitHub Actions workflow runs, for a local check.
# Needs: node >= 20, npm, ffmpeg, headless Chromium (playwright-core).
# Usage: sh scripts/render-local.sh [workers] [fps]
set -e
cd "$(dirname "$0")/.."
WORKERS=${1:-4}
FPS=${2:-24}
[ -d node_modules ] || npm ci
# Fonts are downloaded at runtime (binary TTF/OTF can't be pushed via the
# GitHub connector); fails loudly if a download fails.
sh scripts/fetch-fonts.sh
npx playwright-core install chromium-headless-shell 2>/dev/null || true
START=$(date +%s)
node core/render/video.mjs styles/pop-art/demo --fps "$FPS" --workers "$WORKERS" --out out/pop-art-52s.mp4
echo "render took $(( $(date +%s) - START ))s for 52s at ${FPS}fps with ${WORKERS} workers"
ls -lh out/
