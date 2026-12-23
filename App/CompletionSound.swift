import AppKit

/// The ding when a task is checked off, in the app or on the widget. The app plays it
/// for both, so the widget is silent while the app isn't running.
enum CompletionSound {
    static let settingKey = "playsCompletionSound"

    /// Any sound in /System/Library/Sounds, such as Glass, Ping, Hero or Tink.
    private static let sound = NSSound(named: "Glass")

    static func play() {
        guard UserDefaults.standard.object(forKey: settingKey) as? Bool ?? true else { return }
        sound?.stop() // Starts over when several tasks are checked off quickly.
        sound?.play()
    }
}
