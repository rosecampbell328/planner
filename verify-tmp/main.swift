import AppKit
// Runs inside a copy of the widget's bundle, so Bundle.main is the widget.
print("bundle", Bundle.main.bundleIdentifier ?? "nil", "group", TaskStore.appGroupID ?? "nil")
let missing = CompletionSound.allCases.filter { (NSSound(named: $0.rawValue)?.duration ?? 0) < 0.05 }
print(missing.isEmpty ? "ok   widget has every sound" : "FAIL missing \(missing)")
MainActor.assumeIsolated { CompletionSound.playFromWidget() }
let playing = Mirror(reflecting: NSSound(named: "Music Box")!.isPlaying).subjectType == Bool.self && NSSound(named: "Music Box")!.isPlaying
print("playing:", playing)
RunLoop.main.run(until: .now + 2.5)
