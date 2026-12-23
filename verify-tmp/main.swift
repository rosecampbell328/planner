import SwiftUI
var bad = 0
func check(_ n: String, _ ok: Bool) { if !ok { bad += 1 }; print(ok ? "ok  " : "FAIL", n) }
let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try! FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
let store = TaskStore(directory: tmp)
for i in 0..<4 { try! store.add(title: "t\(i)", dueDate: .now) }
try! store.setCompleted(true, id: store.load()[3].id)
@MainActor func go() {
    func wait() { RunLoop.main.run(until: .now + 1) }
    check("Glass exists", NSSound(named: "Glass") != nil)
    let m = PlannerModel(store: store); wait()
    check("silent at launch", plays == 0)
    m.setCompleted(true, m.tasks[0]); wait(); check("one ding in app", plays == 1)
    try! store.setCompleted(true, id: m.tasks[1].id); wait(); check("one ding from widget", plays == 2)
    m.setCompleted(false, m.tasks[0]); m.add(title: "new", dueDate: .now); m.delete(m.tasks[2]); wait(); check("silent otherwise", plays == 2)
    m.setCompleted(true, m.tasks[0]); wait(); check("dings again", plays == 3)
}
MainActor.assumeIsolated { go() }
print("failures:", bad); if bad > 0 { exit(1) }
