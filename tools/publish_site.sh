#!/usr/bin/env bash
# Publish the site, with the Android app beside it. Run from Git Bash on Kyle's PC:
#   bash tools/publish_site.sh
# The app is added here, not kept in docs/, because docs/ is what gets packed into the app.
# It is the newest release that passed the emulator test (never a pre-release).
set -euo pipefail
cd "$(dirname "$0")/.."
PATH="$PATH:/c/Program Files/GitHub CLI:/c/Program Files/nodejs:/c/Users/kyleh/AppData/Roaming/npm"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cp -r docs/. "$W/"
gh release download --pattern doodle-pad.apk --dir "$W"
[ -s "$W/doodle-pad.apk" ] || { echo "no app to publish; stopping" >&2; exit 1; }
printf '/doodle-pad.apk\n  Content-Type: application/vnd.android.package-archive\n  Cache-Control: no-cache\n' > "$W/_headers"
wrangler pages deploy "$(cygpath -m "$W")" --project-name doodle-pad --branch main --commit-dirty=true
