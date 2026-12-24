set -o pipefail
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|warning: [^U]|BUILD"
A=DDsigned/Build/Products/Debug/Planner.app; ls $A/Contents/PlugIns/PlannerWidget.appex/Contents/Resources
cp -R $A/Contents/PlugIns/PlannerWidget.appex T.app
swiftc -swift-version 5 -target arm64-apple-macos14.0 Shared/*.swift verify-tmp/main.swift -o T.app/Contents/MacOS/vt || exit 1
echo "== app not running: should play"; T.app/Contents/MacOS/vt
cp -R $A /Applications/; open /Applications/Planner.app; sleep 5
echo "== app running: should stay quiet"; T.app/Contents/MacOS/vt; pgrep -l Planner
