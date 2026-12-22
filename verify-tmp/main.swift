import SwiftUI
import AppKit
import WidgetKit

var log = ""
var failures = 0
func check(_ n: String, _ ok: Bool) { if !ok { failures += 1 }; log += (ok ? "ok   " : "FAIL ") + n + "\n" }
let cal = Calendar.current
let now = cal.date(from: DateComponents(year: 2026, month: 3, day: 5, hour: 23, minute: 50))! // DST on Mar 8 in US
func d(_ n: Int, _ base: Date = now) -> Date { cal.date(byAdding: .day, value: n, to: base)! }
for (n, g) in [(-400, TaskGroup.earlier), (-1, .earlier), (0, .today), (1, .tomorrow), (2, .thisWeek), (6, .thisWeek), (7, .later), (4000, .later)] {
    check("group \(n)", TaskGroup(dueDate: cal.startOfDay(for: d(n)), now: now) == g)
}
check("tomorrow becomes today", TaskGroup(dueDate: d(1), now: cal.startOfDay(for: d(1))) == .today)
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try! FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
let store = TaskStore(directory: tmp)
check("empty", try! store.load().isEmpty)
try! store.add(title: "A", dueDate: now)
var t = try! store.load()
check("roundtrip", t.count == 1 && t[0].dueDate == cal.startOfDay(for: now))
try! store.setCompleted(true, id: t[0].id); try! store.setCompleted(true, id: t[0].id)
check("completed hidden", try! store.load().planned(now: now).isEmpty && store.load()[0].isCompleted)
try! store.setCompleted(false, id: t[0].id)
check("uncomplete", try! store.load()[0].completedAt == nil)
DispatchQueue.concurrentPerform(iterations: 40) { i in try! TaskStore(directory: tmp).add(title: "c\(i)", dueDate: now) }
check("concurrent adds kept", try! store.load().count == 41)
let file = tmp.appendingPathComponent("tasks.json")
try! "garbage".write(to: file, atomically: true, encoding: .utf8)
check("corrupt file preserved", (try? store.add(title: "x", dueDate: now)) == nil && (try! String(contentsOf: file, encoding: .utf8)) == "garbage")
try! FileManager.default.removeItem(at: file)
let many = (0..<30).map { TodoTask(title: "Task \($0)", dueDate: d($0 - 3)) }
for h in stride(from: CGFloat(0), through: 700, by: 7) { for c in 1...2 {
    let l = WidgetLayout(sections: many.planned(now: now), columnCount: c, height: h)
    var shown = 0
    for (i, col) in l.columns.enumerated() {
        var used: CGFloat = 0; var last = false
        for line in col { if case .task = line { used += WidgetLayout.taskHeight; shown += 1; last = false } else { used += WidgetLayout.headerHeight; last = true } }
        if i == l.columns.count - 1 && l.hiddenCount > 0 && h >= 16 { used += WidgetLayout.moreHeight }
        if used > max(h, 16) || last { check("layout h=\(h) c=\(c)", false) }
    }
    if shown + l.hiddenCount != 30 { check("layout count h=\(h) c=\(c)", false) }
} }
check("layout sweep done", true)

// Snapshots
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let out = URL(fileURLWithPath: "out"); try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
@MainActor func snap<V: View>(_ v: V, _ name: String, _ size: CGSize?) {
    let host = NSHostingView(rootView: v)
    let s = size ?? host.fittingSize
    let w = NSWindow(contentRect: CGRect(origin: .zero, size: s), styleMask: [.borderless], backing: .buffered, defer: false)
    w.appearance = NSAppearance(named: .darkAqua)
    w.contentView = host; host.frame = CGRect(origin: .zero, size: s); w.orderFrontRegardless()
    RunLoop.main.run(until: .now + 1.0)
    let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
    host.cacheDisplay(in: host.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
    log += "snap \(name) \(s)\n"; w.orderOut(nil)
}
let real = Date.now
let items: [(String, Int)] = [("Return the library books that were due ages ago, all seven of them", -3), ("Call the dentist", -1), ("Water the plants", 0), ("Reply to Grandma", 0), ("Buy oat milk", 0), ("Bake banana bread", 1), ("Wrap presents", 1), ("Tidy desk", 3), ("Yoga class", 5), ("Plan weekend trip", 9), ("Renew passport", 40), ("Book flights", 200), ("Dentist again", 210), ("Taxes", 100), ("Sew button", 12), ("Paint shelf", 14), ("Knit scarf", 16), ("Plant bulbs", 18), ("Clean oven", 20), ("Fix lamp", 22), ("Sort photos", 24), ("Letter to Mia", 26), ("Descale kettle", 28), ("Frame print", 30), ("Oil bike", 32), ("Donate coats", 34), ("Mend jeans", 36)]
for (n, k) in items { try! store.add(title: n, dueDate: d(k, real)) }
try! store.add(title: "Feed the cat", dueDate: real)
let cat = try! store.load().last!; try! store.setCompleted(true, id: cat.id)
UserDefaults.standard.set(true, forKey: "showsCompleted")
MainActor.assumeIsolated {
    let entry = PlannedEntry(date: real, tasks: try! store.load())
    for (n, f, s) in [("medium", WidgetFamily.systemMedium, CGSize(width: 364, height: 170)), ("large", .systemLarge, CGSize(width: 364, height: 382)), ("xl", .systemExtraLarge, CGSize(width: 764, height: 382))] {
        let v = PlannedWidgetView(entry: entry).environment(\.colorScheme, .dark).padding(16).frame(width: s.width, height: s.height).background(Theme.background)
        if f == .systemExtraLarge { snap(v.environment(\.widgetFamily, f), n, s) } else { snap(v.environment(\.widgetFamily, f), n, s) }
    }
    let model = PlannerModel(store: store)
    snap(ContentView().environmentObject(model), "window", CGSize(width: 440, height: 1150))
    snap(AddTaskSheet().environmentObject(model), "sheet", nil)
    snap(MenuBarView().environmentObject(model), "menubar", nil)
    // External change (as from the widget) is picked up live.
    let before = model.tasks.count
    try! TaskStore(directory: tmp).add(title: "from widget", dueDate: real)
    RunLoop.main.run(until: .now + 1)
    check("folder watcher reloads", model.tasks.count == before + 1)
}
log += "failures: \(failures)\n"
print(log)
