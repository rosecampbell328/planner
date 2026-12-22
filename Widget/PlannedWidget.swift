import SwiftUI
import WidgetKit

@main
struct PlannedWidgetBundle: WidgetBundle {
    var body: some Widget {
        PlannedWidget()
    }
}

struct PlannedWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PlannedWidget", provider: PlannedProvider()) { entry in
            PlannedWidgetView(entry: entry)
                .containerBackground(Theme.background, for: .widget)
        }
        .configurationDisplayName("Planned")
        .description("Your tasks, grouped by when they're due.")
        .supportedFamilies([.systemMedium, .systemLarge, .systemExtraLarge])
    }
}

struct PlannedEntry: TimelineEntry {
    let date: Date
    /// nil when the task file couldn't be read.
    let tasks: [TodoTask]?
}

struct PlannedProvider: TimelineProvider {
    func placeholder(in context: Context) -> PlannedEntry {
        PlannedEntry(date: .now, tasks: Self.sampleTasks)
    }

    func getSnapshot(in context: Context, completion: @escaping (PlannedEntry) -> Void) {
        let tasks = context.isPreview ? Self.sampleTasks : try? TaskStore.shared.load()
        completion(PlannedEntry(date: .now, tasks: tasks))
    }

    /// One entry for now and one for each coming midnight. Tasks are grouped relative
    /// to the entry's date, so Tomorrow becomes Today the moment the day changes.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PlannedEntry>) -> Void) {
        let now = Date.now
        let tasks = try? TaskStore.shared.load()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let midnights = (1...3).compactMap { days in
            calendar.date(byAdding: .day, value: days, to: today).map(calendar.startOfDay(for:))
        }
        let entries = ([now] + midnights).map { PlannedEntry(date: $0, tasks: tasks) }
        completion(Timeline(entries: entries, policy: midnights.first.map { .after($0) } ?? .atEnd))
    }

    private static var sampleTasks: [TodoTask] {
        let samples = [
            ("Water the plants", 0), ("Reply to Grandma", 0), ("Pick up library book", 1),
            ("Bake banana bread", 3), ("Plan weekend trip", 9),
        ]
        return samples.map { title, days in
            TodoTask(title: title, dueDate: Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now)
        }
    }
}
