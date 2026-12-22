#!/bin/bash
# Temporary: results are surfaced as annotations.
R=report.txt; : > $R
note(){ python3 - "$1" "$2" <<'P'
import sys
s=open(sys.argv[2],errors="replace").read()[-60000:]
print(f"::notice title={sys.argv[1]}::"+s.replace("%","%25").replace("\r","").replace("\n","%0A"))
P
}
mkdir -p src out
for f in Shared/*.swift Widget/*.swift App/*.swift; do sed 's/^@main$//' "$f" > src/$(basename $f); done
{ sw_vers; xcodebuild -version
swiftc -swift-version 5 -target arm64-apple-macos14.0 src/*.swift verify-tmp/main.swift -o vt && ./vt
} >> $R 2>&1
note checks $R

S=run.txt; : > $S
{
xcodebuild build -project Planned.xcodeproj -scheme Planned -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual 2>&1 | grep -E "error|warning|BUILD" 
A=DDsigned/Build/Products/Debug/Planned.app
codesign -d --entitlements - $A 2>&1; codesign -d --entitlements - $A/Contents/PlugIns/*.appex 2>&1
plutil -p $A/Contents/Info.plist
cat > win.swift <<'W'
import CoreGraphics
for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String:Any]] where ["Planned","UserNotificationCenter"].contains(w[kCGWindowOwnerName as String] as? String ?? "") { print(w[kCGWindowOwnerName as String]!, w[kCGWindowLayer as String]!, w[kCGWindowBounds as String]!) }
W
swiftc win.swift -o win
cp -R $A /Applications/
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
$LS -u $PWD/$A; $LS -f /Applications/Planned.app
echo "== launch"; open /Applications/Planned.app; sleep 6; ./win; screencapture -x out/s1.png
echo "== url with window open"; open planned://add; sleep 4; ./win; screencapture -x out/s2.png
osascript -e 'tell application "System Events" to key code 53'; sleep 1
echo "== close window"; osascript -e 'tell application "System Events" to keystroke "w" using command down'; sleep 3; ./win; pgrep -l Planned
echo "== url with window closed"; open planned://add; sleep 4; ./win; screencapture -x out/s3.png
echo "== url cold launch"; pkill -x Planned; sleep 2; open planned://add; sleep 6; ./win; screencapture -x out/s4.png
ls -la ~/Library/Group\ Containers/group.com.rose.planned
pluginkit -m -i com.rose.planned.widget
} >> $S 2>&1
note app $S
