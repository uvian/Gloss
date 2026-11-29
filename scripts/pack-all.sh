#!/usr/bin/env bash
# Gloss — Package both Chrome (.zip) and Firefox Desktop/Android (.xpi) release artifacts
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$DIR"

bash scripts/pack-chrome.sh
echo ""
bash scripts/pack-firefox.sh
echo ""

VERSION="$(node -p 'JSON.parse(require("fs").readFileSync("manifest.json","utf8")).version')"
echo "=== Release artifacts ready for v${VERSION} ==="
ls -lh "dist/gloss-chrome-v${VERSION}.zip" "dist/gloss-firefox-v${VERSION}.xpi"
