import Foundation
import WidgetKit

/// Reads and writes the JSON files that the app and the widget share.
///
/// The two run as separate processes, so each change re-reads the file, edits it
/// and saves it while holding a lock. Neither can overwrite the other's changes.
struct TaskStore {
    enum StoreError: LocalizedError {
        case noContainer
        case lockFailed(Int32)

        var errorDescription: String? {
            switch self {
            case .noContainer:
                "The shared App Group folder isn't available. Check the App Group in Signing & Capabilities."
            case .lockFailed(let code):
                "The task file couldn't be opened (\(String(cString: strerror(code)))). Check the App Group in Signing & Capabilities."
            }
        }
    }

    static let shared = TaskStore(directory: appGroupDirectory)

    let directory: URL?

    /// Comes from APP_GROUP_ID in Config/Base.xcconfig, by way of Info.plist.
    static let appGroupID = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String

    private static var appGroupDirectory: URL? {
        appGroupID.flatMap(FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:))
    }

    // MARK: Reading

    func load() throws -> [TodoTask] {
        let data: Data
        do {
            data = try Data(contentsOf: fileURL())
        } catch CocoaError.fileReadNoSuchFile {
            return [] // First launch: nothing saved yet.
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([TodoTask].self, from: data)
    }

    // MARK: Changing

    func add(title: String, dueDate: Date) throws {
        try update { $0.append(TodoTask(title: title, dueDate: dueDate)) }
    }

    func edit(id: UUID, title: String, dueDate: Date) throws {
        try update { tasks in
            guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
            tasks[index].title = title
            tasks[index].dueDate = Calendar.current.startOfDay(for: dueDate)
        }
    }

    /// Returns whether that changed anything.
    @discardableResult
    func setCompleted(_ completed: Bool, id: UUID) throws -> Bool {
        var changed = false
        try update { tasks in
            guard let index = tasks.firstIndex(where: { $0.id == id }),
                  tasks[index].isCompleted != completed else { return }
            tasks[index].completedAt = completed ? .now : nil
            changed = true
        }
        return changed
    }

    func delete(id: UUID) throws {
        try update { $0.removeAll { $0.id == id } }
    }

    func clearCompleted() throws {
        try update { $0.removeAll(where: \.isCompleted) }
    }

    /// If the file exists but can't be read, this throws and leaves it untouched.
    private func update(_ change: (inout [TodoTask]) -> Void) throws {
        try withLock {
            var tasks = try load()
            change(&tasks)
            try save(tasks)
        }
    }

    private func save(_ tasks: [TodoTask]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(tasks).write(to: fileURL(), options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: Appearance

    /// Falls back to the standard look if nothing is saved or it can't be read.
    func loadAppearance() -> Appearance {
        guard let data = try? Data(contentsOf: fileURL("appearance.json")),
              let appearance = try? JSONDecoder().decode(Appearance.self, from: data) else {
            return Appearance()
        }
        return appearance
    }

    func save(_ appearance: Appearance) throws {
        try JSONEncoder().encode(appearance).write(to: fileURL("appearance.json"), options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: Widget sections

    /// The sections closed on the widget. The app keeps track of its own separately.
    func loadWidgetCollapsedGroups() -> Set<TaskGroup> {
        guard let data = try? Data(contentsOf: fileURL("widget-sections.json")),
              let saved = try? JSONDecoder().decode([Int].self, from: data) else {
            return []
        }
        return Set(saved.compactMap(TaskGroup.init(rawValue:)))
    }

    func setWidgetGroup(_ group: TaskGroup, collapsed: Bool) throws {
        var groups = loadWidgetCollapsedGroups()
        if collapsed { groups.insert(group) } else { groups.remove(group) }
        try JSONEncoder().encode(groups.map(\.rawValue).sorted())
            .write(to: fileURL("widget-sections.json"), options: .atomic)
    }

    // MARK: Widget page

    /// The page each size of widget is on. It only counts for the day it was saved,
    /// so every morning starts back at the top.
    private struct WidgetPages: Codable {
        var day: Date
        var pages: [Int: Int]
    }

    func loadWidgetPage(family: Int, now: Date = .now) -> Int {
        loadWidgetPages(now: now).pages[family] ?? 0
    }

    func saveWidgetPage(_ page: Int, family: Int, now: Date = .now) throws {
        var saved = loadWidgetPages(now: now)
        saved.pages[family] = page
        try JSONEncoder().encode(saved).write(to: fileURL("widget-pages.json"), options: .atomic)
    }

    private func loadWidgetPages(now: Date) -> WidgetPages {
        guard let data = try? Data(contentsOf: fileURL("widget-pages.json")),
              let saved = try? JSONDecoder().decode(WidgetPages.self, from: data),
              Calendar.current.isDate(saved.day, inSameDayAs: now) else {
            return WidgetPages(day: now, pages: [:])
        }
        return saved
    }

    // MARK: Files

    private func fileURL(_ name: String = "tasks.json") throws -> URL {
        guard let directory else { throw StoreError.noContainer }
        return directory.appendingPathComponent(name)
    }

    private func withLock(_ body: () throws -> Void) throws {
        guard let directory else { throw StoreError.noContainer }
        let path = directory.appendingPathComponent("tasks.lock").path
        let descriptor = open(path, O_CREAT | O_RDWR, 0o600)
        guard descriptor >= 0 else { throw StoreError.lockFailed(errno) }
        defer { close(descriptor) } // Closing also releases the lock.
        guard flock(descriptor, LOCK_EX) == 0 else { throw StoreError.lockFailed(errno) }
        try body()
    }
}
