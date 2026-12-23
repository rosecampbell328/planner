brew install -q cliclick >/dev/null 2>&1
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|BUILD"
mkdir -p out; cp -R DDsigned/Build/Products/Debug/Planner.app /Applications/
G=~/Library/Group\ Containers/group.com.rose.planned
cat > win.swift <<'W'
import CoreGraphics
let a = CommandLine.arguments.dropFirst().compactMap { Double($0) }
for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]] where w[kCGWindowOwnerName as String] as? String == "Planner" {
    let b = CGRect(dictionaryRepresentation: w[kCGWindowBounds as String] as! CFDictionary)!
    if a.isEmpty { print(b) } else if b.width >= a[0], b.width <= a[1], b.height >= a[2] { print(Int(b.minX), Int(b.minY), Int(b.width), Int(b.height)); break }
}
W
swiftc win.swift -o win
shot(){ screencapture -x out/$1.png; }
look(){ echo "$1: $(cat "$G/appearance.json" 2>&1)"; }
open /Applications/Planner.app; sleep 4
T=$(date +%F); O=$(date -v-2d +%F)
echo "[{\"id\":\"51BD55B5-24B2-420C-9009-35D169065001\",\"title\":\"Water the plants\",\"dueDate\":\"$T\"},{\"id\":\"51BD55B5-24B2-420C-9009-35D169065002\",\"title\":\"Done today\",\"dueDate\":\"$T\",\"completedAt\":\"${T}T01:00:00Z\"},{\"id\":\"51BD55B5-24B2-420C-9009-35D169065003\",\"title\":\"Done long ago\",\"dueDate\":\"$O\",\"completedAt\":\"${O}T01:00:00Z\"}]" > "$G/t.json"; mv "$G/t.json" "$G/tasks.json"; sleep 1
cliclick c:656,116; sleep 2; shot u1; ./win
# Popover content is 300 wide; positions are measured up from its bottom.
pop(){ read PX PY PW PH <<< "$(./win 300 345 300)"; M=$(((PW-300)/2)); cliclick c:$((PX+M+$1)),$((PY+PH-M-352+$2)); sleep 1.5; }
pop 133 54; look mint; pop 238 117; look white; pop 263 251; shot u2
pop 200 202; look size; shot u3
pop 273 54; sleep 1; ./win; shot u4
read X Y W H <<< "$(./win 180 299 200)"; echo "panel $X $Y $W $H"
cliclick c:$((X+W/2+45)),$((Y+H/2-20)); sleep 2; look custom; shot u5
pkill -x Planner; sleep 1; open /Applications/Planner.app; sleep 4; shot u6
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i planner
true
