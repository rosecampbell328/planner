set -o pipefail
brew install -q cliclick >/dev/null 2>&1
mkdir -p src out; for f in Shared/*.swift App/*.swift; do sed 's/^@main$//' "$f" > src/$(basename $f); done
sed -i '' 's/^import AppKit/import AppKit\
var plays = 0/; s/^    static func play() {/    static func play() { plays += 1/' src/CompletionSound.swift
swiftc -swift-version 5 -target arm64-apple-macos14.0 src/*.swift verify-tmp/main.swift -o vt && ./vt || F=1
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|warning:.*[Ii]con|BUILD"
cp -R DDsigned/Build/Products/Debug/Planner.app /Applications/
plutil -p /Applications/Planner.app/Contents/Info.plist | grep -i icon; ls -la /Applications/Planner.app/Contents/Resources
codesign --verify --deep --strict /Applications/Planner.app && echo "ok signed"
open /Applications/Planner.app; sleep 5; cliclick c:656,116; sleep 2; screencapture -x out/u1.png
open -a Finder /Applications; sleep 3; screencapture -x out/u2.png
exit ${F:-0}
