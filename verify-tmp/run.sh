set -o pipefail
brew install -q cliclick >/dev/null 2>&1
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|BUILD"
A=DDsigned/Build/Products/Debug/Planner.app; mkdir -p out; cp -R $A /Applications/; cp -R $A T.app
swiftc -swift-version 5 App/CompletionSound.swift verify-tmp/main.swift -o T.app/Contents/MacOS/vt && T.app/Contents/MacOS/vt || F=1
open /Applications/Planner.app; sleep 5; cliclick c:656,116; sleep 2; screencapture -x out/u1.png
W=$(osascript -e 'tell application "System Events" to tell process "Planner" to get size of windows'); echo "$W"
# The sound picker sits near the bottom right of the popup.
cliclick c:730,493; sleep 2; screencapture -x out/u2.png
osascript -e 'tell application "System Events" to keystroke "Church"' -e 'delay 0.5' -e 'tell application "System Events" to key code 36'; sleep 2; screencapture -x out/u3.png
defaults read ~/Library/Containers/com.rose.planned/Data/Library/Preferences/com.rose.planned 2>&1 | grep -i sound
exit ${F:-0}
