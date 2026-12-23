#!/usr/bin/env bash
# Build, sign and publish the Android app. Run from Git Bash on Kyle's PC, after pushing:
#   bash tools/release_apk.sh
# The release starts as a pre-release, so the download link keeps giving the previous app
# until the emulator test passes.
set -euo pipefail
cd "$(dirname "$0")/.."
PATH="$PATH:/c/Program Files/GitHub CLI"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
newest() { gh run list --workflow "$1" --limit 1 --json databaseId --jq '.[0].databaseId // 0'; }
run() { # workflow, then its inputs; prints the run id once it passed
  local before id; before=$(newest "$1"); gh workflow run "$@" >&2
  for _ in $(seq 30); do sleep 2; id=$(newest "$1"); [ "$id" != "$before" ] && break; done
  [ "$id" != "$before" ] || { echo "the run never started" >&2; return 1; }
  gh run watch "$id" --exit-status --interval 10 >/dev/null || { echo "failed: gh run view $id --log-failed" >&2; return 1; }
  echo "$id"
}
ID=$(run apk.yml)
N=$(gh run view "$ID" --json number --jq .number)
gh run download "$ID" -n unsigned-apk -D "$W"
python tools/sign_apk.py "$(cygpath -m "$W")/unsigned.apk" "$(cygpath -m "$W")/doodle-pad.apk"
gh release create "apk-$N" "$W/doodle-pad.apk" --prerelease --title "Doodle Pad 1.$N" \
  --notes "Install on the tablet from https://doodle-pad.pages.dev/get"
echo "published apk-$N as a pre-release; testing it"
run apk-test.yml -f tag="apk-$N"
gh release edit "apk-$N" --prerelease=false --latest
bash tools/publish_site.sh
echo "apk-$N is now the download"
