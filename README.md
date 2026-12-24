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

Click a section's name to close or open it, in the app or on the widget. Each remembers its own.

When there are more tasks than fit, use the arrows at the top of the widget to move between pages. (macOS doesn't let widgets scroll.) It goes back to the first page each day.

If the widget looks gray when other windows are in front, set **System Settings → Desktop & Dock → Widgets → Widget style** to **Full-color**.

## Change the look

Click **…** in the Planner window to change the background color, task bar color, font and font size, to show completed tasks, or to pick the sound for finished tasks or turn it off. The widget follows your colors and font, but keeps its own text size so its rows fit.

The starting look and the swatches on offer are in [`Shared/Theme.swift`](Shared/Theme.swift). Anything you've picked in the **…** menu is used instead, until you click **Reset look**.

The app icon is drawn in [`Design/AppIcon.svg`](Design/AppIcon.svg); the sizes macOS uses are in `App/Assets.xcassets`. The bell sounds are made by `Design/make_sounds.py`.

Press **⌘R** in Xcode to preview a change to the code. To rebuild and update the copy in **Applications**, run:

```bash
~/planner/install.sh
```

## Where things are

| Folder | What's inside |
| --- | --- |
| `App/` | Main window, task sheet, options menu, menu bar item |
| `Widget/` | The desktop widget |
| `Shared/` | Task model, JSON store, grouping, theme, checkbox intent (compiled into both) |
| `Config/` | Bundle ID, App Group and signing settings |
