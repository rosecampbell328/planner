#!/bin/bash
# Rebuilds Planner and replaces the copy in Applications.
# Usage: ./install.sh
set -euo pipefail
cd "$(dirname "$0")"

app="/Applications/Planner.app"
built="build/Build/Products/Debug/Planner.app"
log="build/install.log"

fail() {
    echo "✗ $1" >&2
    exit 1
}

# Use the full Xcode even if the command line tools are selected.
if [ -z "${DEVELOPER_DIR:-}" ] && [ -d /Applications/Xcode.app ]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

command -v xcodegen >/dev/null || fail "XcodeGen isn't installed. Run: brew install xcodegen"
grep -Eq '^ *DEVELOPMENT_TEAM *= *[A-Z0-9]+' Config/Local.xcconfig 2>/dev/null ||
    fail "Add your Team ID to Config/Local.xcconfig first (see README.md)."

mkdir -p build
echo "Building Planner (the first time takes a few minutes)…"
xcodegen generate --quiet
if ! xcodebuild build -project Planner.xcodeproj -scheme Planner -configuration Debug \
    -destination "platform=macOS,arch=$(uname -m)" -derivedDataPath build \
    -allowProvisioningUpdates >"$log" 2>&1; then
    grep -E "error:" "$log" | sort -u >&2 || tail -20 "$log" >&2
    fail "The build failed, so your installed app wasn't changed. Full log: $log"
fi
codesign --verify --deep --strict "$built" || fail "The new app isn't signed correctly, so it wasn't installed."

echo "Installing…"
pkill -x Planner || true
while pgrep -x Planner >/dev/null; do sleep 0.2; done
rm -rf "$app"
# Moving it, rather than copying, leaves macOS only one widget to choose from.
mv "$built" "$app"

# Restart the widget system so the desktop shows the new version. macOS relaunches it.
killall PlannerWidget chronod NotificationCenter 2>/dev/null || true
open "$app"
echo "✓ Planner is updated and running."
