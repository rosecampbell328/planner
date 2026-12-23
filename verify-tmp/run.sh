brew install -q cliclick >/dev/null 2>&1
xcodebuild build -project Planner.xcodeproj -scheme Planner -destination 'platform=macOS' -derivedDataPath DDsigned CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual APP_GROUP_ID=group.com.rose.planned | grep -E "error:|BUILD"
mkdir -p out; cp -R DDsigned/Build/Products/Debug/Planner.app /Applications/
G=~/Library/Group\ Containers/group.com.rose.planned
open /Applications/Planner.app; sleep 4
defaults write com.rose.planned showsCompleted -bool true
python3 - "$G" <<'P'
import json,sys,datetime as d,os
t=d.date.today(); r=[]
for i,(n,k,c) in enumerate([("Call the dentist",-1,0),("Water the plants",0,0),("Reply to Grandma",0,0),("Bake bread",1,0),("Book flights",60,0),("Done today",0,1)]):
    x=dict(id=f"51BD55B5-24B2-420C-9009-35D16906500{i}",title=n,dueDate=str(t+d.timedelta(k)))
    if c: x["completedAt"]=f"{t}T01:00:00Z"
    r.append(x)
p=sys.argv[1]; json.dump(r,open(p+"/t.json","w")); os.replace(p+"/t.json",p+"/tasks.json")
P
osascript -e 'tell application "Planner" to quit' ; sleep 1; pkill -x Planner; sleep 1; open /Applications/Planner.app; sleep 4
shot(){ screencapture -x out/$1.png; }
shot u1
# "Earlier" heading, then "Today", which moves up once Earlier is closed.
cliclick c:345,170; sleep 1.5; shot u2
cliclick c:345,214; sleep 1.5; shot u3
pkill -x Planner; sleep 1; open /Applications/Planner.app; sleep 4; shot u4
cliclick c:345,170; sleep 1.5; shot u5
true
