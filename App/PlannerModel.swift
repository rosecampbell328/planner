import AppKit
import Combine

/// What the app's views show: the tasks on disk, plus the current day.
@MainActor
final class PlannerModel: ObservableObject {
    @Published private(set) var tasks: [TodoTask] = []
    @Published private(set) var now = Date.now
    @Published var isAddingTask = false
    @Published var errorMessage: String?

    private let store: TaskStore
    private var folderWatcher: DispatchSourceFileSystemObject?
    private var cancellables: Set<AnyCancellable> = []

    init(store: TaskStore = .shared) {
        self.store = store
        reload()
        watchFolder()

        // Regroup when the day or time zone changes, and catch up when the app comes forward.
        let names: [Notification.Name] = [
            .NSCalendarDayChanged, .NSSystemTimeZoneDidChange, NSApplication.didBecomeActiveNotification,
        ]
        for name in names {
            NotificationCenter.default.publisher(for: name)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in self?.reload() }
                .store(in: &cancellables)
        }
    }

    var sections: [TaskSection] { tasks.planned(now: now) }

    var todaysTasks: [TodoTask] {
        sections.first { $0.group == .today }?.tasks ?? []
    }

    var completedTasks: [TodoTask] {
        tasks.filter(\.isCompleted)
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    // MARK: Actions

    /// Returns false if the title is blank or saving failed, so the caller can keep the text.
    @discardableResult
    func add(title: String, dueDate: Date) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return false }
        return perform { try store.add(title: title, dueDate: dueDate) }
    }

    func setCompleted(_ completed: Bool, _ task: TodoTask) {
        perform { try store.setCompleted(completed, id: task.id) }
    }

    func delete(_ task: TodoTask) {
        perform { try store.delete(id: task.id) }
    }

    func clearCompleted() {
        perform { try store.clearCompleted() }
    }

    @discardableResult
    private func perform(_ change: () throws -> Void) -> Bool {
        do {
            try change()
            reload()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: Staying in sync

    private func reload() {
        now = .now
        do {
            tasks = try store.load()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Picks up tasks checked off on the widget while the app is open. It watches the
    /// folder because each save replaces the file.
    private func watchFolder() {
        guard let path = store.directory?.path else { return }
        let descriptor = open(path, O_EVTONLY)
        guard descriptor >= 0 else { return }
        let watcher = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: descriptor, eventMask: .write, queue: .main
        )
        watcher.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.reload() }
        }
        watcher.setCancelHandler { close(descriptor) }
        watcher.resume()
        folderWatcher = watcher
    }
}
