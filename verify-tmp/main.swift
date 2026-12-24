import AppKit
var bad = 0
for s in CompletionSound.allCases { let n = NSSound(named: s.rawValue); let ok = (n?.duration ?? 0) > 0.05; if !ok { bad += 1 }; print(ok ? "ok  " : "FAIL", s.rawValue, n?.duration ?? -1) }
print("lists cover all:", Set(CompletionSound.bells + CompletionSound.builtIn).count == CompletionSound.allCases.count)
UserDefaults.standard.set("Church Bell", forKey: "completionSound"); CompletionSound.play(); print("played without crashing")
UserDefaults.standard.removeObject(forKey: "completionSound"); print("failures:", bad); exit(bad > 0 ? 1 : 0)
