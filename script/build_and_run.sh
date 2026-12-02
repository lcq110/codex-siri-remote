#!/bin/bash
set -euo pipefail

mode="${1:-run}"
repo_root="$(cd "$(dirname "$0")/.." && pwd)"
# Keep Finder metadata from a cloud-synced checkout out of the signed bundle.
app_bundle="${HYPERVIBE_APP_BUNDLE_PATH:-${TMPDIR:-/tmp}/codex-siri-remote-build/HyperVibe.app}"
export HYPERVIBE_APP_BUNDLE_PATH="$app_bundle"
case "$mode" in
  run|--build-only|--logs|--verify|--debug) ;;
  *) echo "usage: $0 [run|--build-only|--logs|--verify|--debug]" >&2; exit 2 ;;
esac

if [ "$mode" != "--build-only" ]; then
  pkill -x HyperVibe || true
fi
cd "$repo_root/app"
bash build.sh
bash create_app_bundle.sh

case "$mode" in
  --build-only) exit 0 ;;
  --debug) exec lldb -- "$app_bundle/Contents/MacOS/HyperVibe" ;;
esac
open -n "$app_bundle"
case "$mode" in
  --logs) exec tail -F /tmp/hypervibe.log ;;
  --verify) sleep 1; pgrep -x HyperVibe ;;
esac
