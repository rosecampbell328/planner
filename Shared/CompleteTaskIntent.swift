import AppIntents
import Foundation

/// Runs when a checkbox is clicked on the widget.
///
/// As an `AudioPlaybackIntent` it runs in the app rather than the widget, which can't make
/// sounds. If the app isn't running, macOS starts it in the background.
///
/// It marks the task done rather than toggling it, so a second click on a widget
/// that hasn't redrawn yet can't bring the task back.
struct CompleteTaskIntent: AudioPlaybackIntent {
    static let title: LocalizedStringResource = "Complete Task"
    static let isDiscoverable = false

    @Parameter(title: "Task ID")
    var taskID: String

    init() {}

    init(taskID: UUID) {
        self.taskID = taskID.uuidString
    }

    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: taskID), try TaskStore.shared.setCompleted(true, id: id) {
            await CompletionSound.play()
        }
        return .result()
    }
}
