import AppKit
import Combine

/// What the app's views show: the tasks on disk, plus the current day.
@MainActor
final class PlannerModel: ObservableObject {
    @Published private(set) var tasks: [TodoTask] = []
    @Published private(set) var now = Date.now
    @Published var appearance: Appearance
    /// The sheet that's open, if any.
    @Published var editor: TaskEditor?
    @Published var errorMessage: String?

    private let store: TaskStore
    private var folderWatcher: DispatchSourceFileSystemObject?
    private var cancellables: Set<AnyCancellable> = []

    init(store: TaskStore = .shared) {
        self.store = store
        appearance = store.loadAppearance()
        reload()
        watchFolder()

        // Wait for a pause before saving, since dragging in the color window sends many changes.
        $appearance
            .dropFirst()
            .removeDuplicates()
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] appearance in self?.save(appearance) }
            .store(in: &cancellables)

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

    /// Completed tasks due today or later, soonest first.
    var upcomingCompletedTasks: [TodoTask] {
        let today = Calendar.current.startOfDay(for: now)
        return tasks.filter { $0.isCompleted && $0.dueDate >= today }
            .sorted { ($0.dueDate, $0.title.localizedLowercase) < ($1.dueDate, $1.title.localizedLowercase) }
    }

    var completedCount: Int { tasks.filter(\.isCompleted).count }

    // MARK: Actions

    /// Opens the "New task" sheet, unless a sheet with unsaved changes is already open.
    func startAdding() {
        if editor == nil { editor = .new }
    }

    /// Returns false if the title is blank or saving failed, so the caller can keep the text.
    @discardableResult
    func add(title: String, dueDate: Date) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return false }
        return perform { try store.add(title: title, dueDate: dueDate) }
    }

    /// Like `add`, returns false if the title is blank or saving failed.
    func edit(_ task: TodoTask, title: String, dueDate: Date) -> Bool {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return false }
        return perform { try store.edit(id: task.id, title: title, dueDate: dueDate) }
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

    private func save(_ appearance: Appearance) {
        do {
            try store.save(appearance)
        } catch {
            errorMessage = error.localizedDescription
        }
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
            let openTasks = Set(tasks.filter { !$0.isCompleted }.map(\.id))
            tasks = try store.load()
            errorMessage = nil
            // Comparing with what was showing also catches tasks checked off on the widget.
            if tasks.contains(where: { $0.isCompleted && openTasks.contains($0.id) }) {
                CompletionSound.play()
            }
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
