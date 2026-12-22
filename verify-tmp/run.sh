xcodebuild build -project Planned.xcodeproj -scheme Planned -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual | grep -E "error|warning|BUILD"
mkdir -p out; cp -R DDsigned/Build/Products/Debug/Planned.app /Applications/
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/Planned.app
open planned://add; sleep 5; screencapture -x out/s1.png
osascript -e 'tell application "System Events" to keystroke "Hello from CI"'; sleep 1; screencapture -x out/s2.png
osascript -e 'tell application "System Events" to key code 36'; sleep 2; screencapture -x out/s3.png
osascript -e 'tell application "System Events" to keystroke "n" using command down'; sleep 2; screencapture -x out/s4.png
osascript -e 'tell application "System Events" to key code 53'; sleep 1
osascript -e 'tell application "System Events" to tell process "Planned" to click menu bar item 1 of menu bar 2'; sleep 2; screencapture -x out/s5.png
ls -la ~/Library/Group\ Containers/group.com.rose.planned; cat ~/Library/Group\ Containers/group.com.rose.planned/tasks.json
