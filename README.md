# Planned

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
   open Planned.xcodeproj
   ```

4. Pick the **Planned** scheme and **My Mac**, then press **⌘R**.

`Planned.xcodeproj` is generated, so change `project.yml` instead and run `xcodegen` again. Do the same after adding or removing files.

### If signing fails

Add the matching line to `Config/Local.xcconfig`, then build again.

| Xcode complains about | Add this line |
| --- | --- |
| The App Group `group.com.rose.planned` | `APP_GROUP_ID = $(DEVELOPMENT_TEAM).com.rose.planned` |
| The bundle identifier not being available | `APP_BUNDLE_ID = com.yourname.planned` |

Changing the App Group later starts you with an empty list, because the tasks live in that group's folder.

## Add the widget to your desktop

1. Run the app once so macOS notices the widget. To keep it around, copy `Planned.app` to **Applications** and open it from there.
2. Right-click the desktop and choose **Edit Widgets…**
3. Search for **Planned**, pick medium, large or extra large, and drag it to the desktop.

If the widget looks gray when other windows are in front, set **System Settings → Desktop & Dock → Widgets → Widget style** to **Full-color**.

## Change the look

Every color, font and corner radius is in [`Shared/Theme.swift`](Shared/Theme.swift). Edit it and run again; the app, widget and menu bar all follow.

## Where things are

| Folder | What's inside |
| --- | --- |
| `App/` | Main window, "New task" sheet, menu bar item |
| `Widget/` | The desktop widget |
| `Shared/` | Task model, JSON store, grouping, theme, checkbox intent (compiled into both) |
| `Config/` | Bundle ID, App Group and signing settings |
