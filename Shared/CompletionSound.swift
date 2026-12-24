import AppKit

/// The sound when a task is checked off, in the app or on the widget. While the app is
/// running it plays the sound for both; otherwise the widget plays its own.
///
/// Each name is a file in Shared/Sounds, or a sound that comes with macOS.
enum CompletionSound: String, CaseIterable, Identifiable {
    case littleBell = "Little Bell"
    case deskBell = "Desk Bell"
    case twoNoteChime = "Two-Note Chime"
    case musicBox = "Music Box"
    case windChimes = "Wind Chimes"
    case jingleBells = "Jingle Bells"
    case churchBell = "Church Bell"

    case glass = "Glass"
    case ping = "Ping"
    case hero = "Hero"
    case tink = "Tink"
    case pop = "Pop"
    case purr = "Purr"

    static let bells: [Self] = [
        .littleBell, .deskBell, .twoNoteChime, .musicBox, .windChimes, .jingleBells, .churchBell,
    ]
    static let builtIn: [Self] = [.glass, .ping, .hero, .tink, .pop, .purr]

    static let standard = Self.musicBox
    static let isOnKey = "playsCompletionSound"
    static let choiceKey = "completionSound"
    /// Kept in the App Group so the widget can read them too.
    static let settings = TaskStore.appGroupID.flatMap(UserDefaults.init(suiteName:)) ?? .standard

    private static var playing: NSSound?

    var id: String { rawValue }

    /// Plays the chosen sound, unless sounds are switched off.
    static func play() {
        guard settings.object(forKey: isOnKey) as? Bool ?? true else { return }
        let choice = settings.string(forKey: choiceKey).flatMap(Self.init(rawValue:)) ?? standard
        playing?.stop() // Starts over when several tasks are checked off quickly.
        playing = NSSound(named: choice.rawValue)
        playing?.play()
    }

    /// Called by the widget, which stays quiet if the app is running and will play the sound.
    @MainActor
    static func playFromWidget() {
        let appID = (Bundle.main.bundleIdentifier ?? "").replacingOccurrences(of: ".widget", with: "")
        guard NSRunningApplication.runningApplications(withBundleIdentifier: appID).isEmpty else { return }
        play()

        // Asks macOS not to stop the widget's process until the sound has finished.
        guard let duration = playing?.duration else { return }
        let activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiated, reason: "Playing the completion sound"
        )
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            ProcessInfo.processInfo.endActivity(activity)
        }
    }
}
