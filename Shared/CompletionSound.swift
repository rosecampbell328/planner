import AppKit

/// The sound when a task is checked off, in the app or on the widget. Always played by the
/// app, because macOS doesn't let widgets make sounds; see CompleteTaskIntent.
///
/// Each name is a file in App/Sounds, or a sound that comes with macOS.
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
    /// Kept in the App Group, next to the tasks.
    static let settings = TaskStore.appGroupID.flatMap(UserDefaults.init(suiteName:)) ?? .standard

    private static var playing: NSSound?
    private static var lastPlayed = Date.distantPast

    var id: String { rawValue }

    /// Plays the chosen sound, unless sounds are switched off.
    @MainActor
    static func play() {
        guard settings.object(forKey: isOnKey) as? Bool ?? true else { return }
        // A task checked off on the widget is reported twice: by the intent, and by the
        // app noticing that the file changed.
        guard Date.now.timeIntervalSince(lastPlayed) > 0.3 else { return }
        lastPlayed = .now

        let choice = settings.string(forKey: choiceKey).flatMap(Self.init(rawValue:)) ?? standard
        playing?.stop() // Starts over when several tasks are checked off quickly.
        playing = NSSound(named: choice.rawValue)
        playing?.play()
    }
}
