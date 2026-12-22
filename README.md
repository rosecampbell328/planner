# Planner

A cozy little macOS to-do app with a desktop widget and a menu bar item. Needs macOS 14 or later and Xcode 16 or later.

## Run it

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen):

   ```bash
   brew install xcodegen
   ```

2. Tell Xcode who signs the app. Create `Config/Local.xcconfig` (git ignores it) with your Team ID:

   ```
   DEVELOPMENT_TEAM = ABCDE12345
   ```

   To find the ID, add your Apple account in **Xcode → Settings → Accounts**, then choose **Manage Certificates… → + → Apple Development**. Then run this and copy the 10 characters after `OU=`:

   ```bash
   security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject
   ```

3. Generate the project and open it:

   ```bash
   xcodegen
   ```

   ```bash
   open Planner.xcodeproj
   ```

4. Pick the **Planner** scheme and **My Mac**, then press **⌘R**.

`Planner.xcodeproj` is generated, so change `project.yml` instead and run `xcodegen` again. Do the same after adding or removing files.

### If something goes wrong

| Problem | Fix |
| --- | --- |
| Xcode says the bundle identifier isn't available | Add `APP_BUNDLE_ID = com.yourname.planned` to `Config/Local.xcconfig` and build again |
| The widget says "Couldn't load your tasks" | Check the Team ID in `Config/Local.xcconfig` and rebuild. Then run `killall PlannerWidget chronod NotificationCenter` and add the widget again |
| Planner stops opening after about a week | Free Apple accounts sign apps for a short time. Run `~/planner/install.sh` |

Tasks are saved in `~/Library/Group Containers/<Team ID>.com.rose.planned/tasks.json`. Changing your Team ID or `APP_GROUP_ID` starts a new, empty list.

## Add the widget to your desktop

1. Run the app once so macOS notices the widget. To keep it around, run `~/planner/install.sh`, which puts it in **Applications**.
2. Right-click the desktop and choose **Edit Widgets…**
3. Search for **Planner**, pick medium, large or extra large, and drag it to the desktop.

If the widget looks gray when other windows are in front, set **System Settings → Desktop & Dock → Widgets → Widget style** to **Full-color**.

## Change the look

Every color, font and corner radius is in [`Shared/Theme.swift`](Shared/Theme.swift). The app, widget and menu bar all follow.

Press **⌘R** in Xcode to preview a change. To rebuild and update the copy in **Applications**, run:

```bash
~/planner/install.sh
```

## Where things are

| Folder | What's inside |
| --- | --- |
| `App/` | Main window, "New task" sheet, menu bar item |
| `Widget/` | The desktop widget |
| `Shared/` | Task model, JSON store, grouping, theme, checkbox intent (compiled into both) |
| `Config/` | Bundle ID, App Group and signing settings |
