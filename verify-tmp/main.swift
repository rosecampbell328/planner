import SwiftUI
import WidgetKit
var bad = 0
func check(_ n: String, _ ok: Bool) { if !ok { bad += 1 }; print(ok ? "ok  " : "FAIL", n) }
let now = Date.now, cal = Calendar.current
func d(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: now)! }
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try! FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
let store = TaskStore(directory: tmp)
for (n, k) in [("Call the dentist", -1), ("Water the plants", 0), ("Reply to Grandma about the long weekend and what to bring for dinner", 0), ("Bake banana bread", 1), ("Yoga class", 4), ("Book flights", 60), ("Old done", -2), ("Done today", 0), ("Done later", 9)] { try! store.add(title: n, dueDate: d(k)) }
for t in try! store.load() where t.title.contains("one ") || t.title == "Old done" { if t.title.hasPrefix("Done") || t.title.hasPrefix("Old") { try! store.setCompleted(true, id: t.id) } }
check("color hex roundtrip", [0x45393A, 0xDAF0EE, 0, 0xFFFFFF].allSatisfy { Color(hex: $0).hex == $0 })
var worst = 99.0
for r in stride(from: 0, through: 255, by: 17) { for g in stride(from: 0, through: 255, by: 17) { for b in stride(from: 0, through: 255, by: 17) {
    let c = Color(hex: UInt32(r << 16 | g << 8 | b)); let p = Palette(on: c)
    worst = min(worst, [p.text, p.muted, p.accent, p.overdue].map { $0.contrast(with: c) }.min()!)
} } }
print("worst contrast", worst); check("always readable", worst >= 2.95)
let p0 = Palette(on: Theme.background); check("default colors unchanged", p0.muted.hex == 0xB8A39D && p0.accent.hex == 0xD7AB97 && p0.overdue.hex == 0xE8A3A0 && p0.text.hex == 0xF7E7E1)
for f in FontFamily.allCases.dropFirst(4) { check("font \(f.rawValue)", NSFontManager.shared.availableFontFamilies.contains(f.rawValue)) }
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
@MainActor func snap<V: View>(_ v: V, _ name: String, _ size: CGSize?) {
    let host = NSHostingView(rootView: v); let s = size ?? host.fittingSize
    let w = NSWindow(contentRect: CGRect(origin: .zero, size: s), styleMask: [.borderless], backing: .buffered, defer: false)
    w.contentView = host; host.frame = CGRect(origin: .zero, size: s); w.orderFrontRegardless()
    RunLoop.main.run(until: .now + 0.7)
    let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!; host.cacheDisplay(in: host.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "out/\(name).png")); w.orderOut(nil)
}
MainActor.assumeIsolated {
    UserDefaults.standard.set(true, forKey: "showsCompleted")
    let m = PlannerModel(store: store)
    check("completed filter", m.upcomingCompletedTasks.map(\.title) == ["Done today", "Done later"] && m.completedCount == 3)
    let t = m.tasks[0]
    check("edit", m.edit(t, title: " Call the vet ", dueDate: d(3)) && m.tasks[0].title == "Call the vet" && cal.isDate(m.tasks[0].dueDate, inSameDayAs: d(3)) && m.tasks[0].id == t.id)
    check("blank edit refused", !m.edit(t, title: "  ", dueDate: now))
    _ = m.edit(t, title: "Call the dentist", dueDate: d(-1))
    for (n, a) in [("default", Appearance()), ("mint", Appearance(backgroundHex: 0xDAF0EE, barHex: 0xFFFFFF, fontFamily: .avenir)), ("big", Appearance(backgroundHex: 0xE6E0F2, barHex: 0xD3C8E8, fontFamily: .rounded, fontSize: 22))] {
        m.appearance = a
        snap(ContentView().environmentObject(m), "window-\(n)", CGSize(width: 440, height: 900))
        snap(OptionsPopover().environmentObject(m), "options-\(n)", nil)
        snap(TaskEditorSheet(editor: .edit(m.tasks[0])).environmentObject(m), "sheet-\(n)", nil)
        snap(MenuBarView().environmentObject(m), "menubar-\(n)", nil)
        snap(PlannerWidgetView(family: .systemLarge, entry: PlannerEntry(date: now, tasks: m.tasks, appearance: a)).padding(16).frame(width: 364, height: 382).background(a.background), "widget-\(n)", CGSize(width: 364, height: 382))
    }
    check("appearance saved", store.loadAppearance() == m.appearance)
}
print("failures:", bad); exit(bad == 0 ? 0 : 1)
