import SwiftUI
import WidgetKit
var bad = 0
func check(_ n: String, _ ok: Bool) { if !ok { bad += 1 }; print(ok ? "ok  " : "FAIL", n) }
let now = Date.now, cal = Calendar.current
func d(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: now)! }
let tasks = [("Call the dentist", -1), ("Water the plants", 0), ("Reply to Grandma about the long weekend and dinner", 0), ("Bake banana bread", 1), ("Yoga class", 4), ("Book flights", 60)].map { TodoTask(title: $0.0, dueDate: d($0.1)) } + (0..<20).map { TodoTask(title: "Later thing \($0)", dueDate: d(10 + $0)) }
for h in stride(from: CGFloat(0), through: 700, by: 7) { for c in 1...2 { for n in [0, 1, 3, 26] { for shut in [Set<TaskGroup>(), [.later], [.today, .thisWeek], Set(TaskGroup.allCases)] {
    let s = Array(tasks.prefix(n)).planned(now: now), pages = WidgetLayout(sections: s, collapsed: shut, columnCount: c, height: h).pages
    var ids: [UUID] = []
    for p in pages { if p.count > c || p.isEmpty { check("columns", false) }
        for col in p { var used: CGFloat = 0, lastHeader = false, lines = 0
            for l in col { lines += 1; if case .task(let t, _) = l { used += 27; ids.append(t.id); lastHeader = false } else if case .header(let g, let c) = l { used += 17; lastHeader = !c; if c != shut.contains(g.group) { check("state", false) } } }
            if (used - 3 > h && lines > 2) || lastHeader { check("fit h=\(h) c=\(c) n=\(n)", false) } } }
    if ids != s.filter({ !shut.contains($0.group) }).flatMap({ $0.tasks.map(\.id) }) { check("every task once, in order h=\(h)", false) }
} } } }
check("page sweep done", true)
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try! FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
let store = TaskStore(directory: tmp)
check("first page by default", store.loadWidgetPage(family: 1) == 0)
try! store.saveWidgetPage(2, family: 1); try! store.saveWidgetPage(1, family: 2)
check("page kept per size", store.loadWidgetPage(family: 1) == 2 && store.loadWidgetPage(family: 2) == 1)
check("resets next day", store.loadWidgetPage(family: 1, now: d(1)) == 0)
try! store.setWidgetGroup(.later, collapsed: true); try! store.setWidgetGroup(.today, collapsed: true); try! store.setWidgetGroup(.today, collapsed: false)
check("closed sections saved", store.loadWidgetCollapsedGroups() == [.later])
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
@MainActor func snap<V: View>(_ v: V, _ name: String, _ s: CGSize) {
    let host = NSHostingView(rootView: v)
    let w = NSWindow(contentRect: CGRect(origin: .zero, size: s), styleMask: [.borderless], backing: .buffered, defer: false)
    w.contentView = host; host.frame = CGRect(origin: .zero, size: s); w.orderFrontRegardless(); RunLoop.main.run(until: .now + 0.6)
    let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!; host.cacheDisplay(in: host.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "out/\(name).png")); w.orderOut(nil)
}
MainActor.assumeIsolated {
    let mint = Appearance(backgroundHex: 0xDAF0EE, barHex: 0xFFFFFF, fontFamily: .avenir)
    @MainActor func w(_ n: String, _ f: WidgetFamily, _ a: Appearance, _ page: Int, _ mode: WidgetRenderingMode = .fullColor, _ t: [TodoTask]? = nil, _ shut: Set<TaskGroup> = []) {
        let s = f == .systemMedium ? CGSize(width: 364, height: 170) : CGSize(width: f == .systemLarge ? 364 : 764, height: 382)
        snap(PlannerWidgetView(family: f, renderingMode: mode, entry: PlannerEntry(date: now, tasks: t ?? tasks, appearance: a, page: page, collapsed: shut)).padding(16).frame(width: s.width, height: s.height).background(mode == .fullColor ? a.background : .gray), n, s)
    }
    w("m0", .systemMedium, mint, 0); w("m1", .systemMedium, mint, 1); w("mlast", .systemMedium, Appearance(), 99)
    w("l0", .systemLarge, Appearance(), 0); w("lt", .systemLarge, mint, 1, .accented); w("few", .systemMedium, mint, 3, .fullColor, Array(tasks.prefix(2)))
    w("x0", .systemExtraLarge, mint, 0); w("shut", .systemMedium, mint, 0, .fullColor, nil, [.earlier, .later]); w("allshut", .systemMedium, Appearance(), 0, .fullColor, nil, Set(TaskGroup.allCases)); w("empty", .systemMedium, mint, 0, .fullColor, [])
}
print("failures:", bad); exit(bad == 0 ? 0 : 1)
