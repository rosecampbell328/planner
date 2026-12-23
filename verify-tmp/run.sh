brew install -q cliclick >/dev/null 2>&1
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|warning:|BUILD"
mkdir -p out; cp -R DDsigned/Build/Products/Debug/Planner.app /Applications/
G=~/Library/Group\ Containers/group.com.rose.planned
cat > ax.applescript <<'A'
on run argv
tell application "System Events" to tell process "Planner"
  repeat with w in windows
    repeat with e in (entire contents of w)
      try
        if description of e is (item 1 of argv) then
          click e
          return "clicked " & (item 1 of argv)
        end if
      end try
    end repeat
  end repeat
  return "NOT FOUND " & (item 1 of argv)
end tell
end run
A
ax(){ osascript ax.applescript "$1"; sleep 2; }
shot(){ screencapture -x out/$1.png; }
win(){ osascript -e 'tell application "System Events" to tell process "Planner" to get {name, position, size} of windows'; }
open /Applications/Planner.app; sleep 5
T=$(date +%F); O=$(date -v-2d +%F)
echo "[{\"id\":\"51BD55B5-24B2-420C-9009-35D169065001\",\"title\":\"Water the plants\",\"dueDate\":\"$T\"},{\"id\":\"51BD55B5-24B2-420C-9009-35D169065002\",\"title\":\"Done today\",\"dueDate\":\"$T\",\"completedAt\":\"${T}T01:00:00Z\"},{\"id\":\"51BD55B5-24B2-420C-9009-35D169065003\",\"title\":\"Done long ago\",\"dueDate\":\"$O\",\"completedAt\":\"${O}T01:00:00Z\"}]" > "$G/t.json"; mv "$G/t.json" "$G/tasks.json"; sleep 2
ax Options; shot u1; ax "Background: Mint"; ax "Task bars: White"; shot u2; cat "$G/appearance.json"; echo
ax "Background: any color"; win; shot u3
P=$(osascript -e 'tell application "System Events" to tell process "Planner" to get position of window "Background"' | tr -d ' '); echo "panel $P"
X=${P%,*}; Y=${P#*,}; cliclick c:$((X+80)),$((Y+150)); sleep 2; cat "$G/appearance.json"; echo; shot u4
osascript -e 'tell application "System Events" to tell process "Planner" to click button 1 of window "Background"'; sleep 1
W=$(osascript -e 'tell application "System Events" to tell process "Planner" to get position of window "Planner"' | tr -d ' '); X=${W%,*}; Y=${W#*,}; echo "win $W"
cliclick c:$((X+200)),$((Y+600)); sleep 1; cliclick rc:$((X+150)),$((Y+165)); sleep 1; shot u5
osascript -e 'tell application "System Events"' -e 'key code 125' -e 'key code 36' -e 'end tell'; sleep 2
osascript -e 'tell application "System Events" to keystroke "a" using command down' -e 'tell application "System Events" to keystroke "Edited title"'; sleep 1; shot u6
osascript -e 'tell application "System Events" to key code 36'; sleep 2; shot u7; cat "$G/tasks.json"
pkill -x Planner; sleep 1; open /Applications/Planner.app; sleep 4; shot u8
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i planner
true
