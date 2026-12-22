import SwiftUI

@main
struct PlannerApp: App {
    static let mainWindowID = "main"

    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @StateObject private var model = PlannerModel()

    var body: some Scene {
        Window("Planner", id: Self.mainWindowID) {
            ContentView()
                .environmentObject(model)
        }
        .defaultSize(width: 440, height: 640)
        .commands {
            NewTaskCommands(model: model)
        }

        MenuBarExtra("Planner", systemImage: "checklist") {
            MenuBarView()
                .environmentObject(model)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Closing the window keeps the menu bar item alive.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

private struct NewTaskCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    @ObservedObject var model: PlannerModel

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Task") {
                openWindow(id: PlannerApp.mainWindowID)
                model.isAddingTask = true
            }
            .keyboardShortcut("n")
        }
    }
}
