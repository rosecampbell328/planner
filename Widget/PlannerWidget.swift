import SwiftUI
import WidgetKit

@main
struct PlannerWidgetBundle: WidgetBundle {
    var body: some Widget {
        PlannerWidget()
    }
}

struct PlannerWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PlannerWidget", provider: PlannerProvider()) { entry in
            PlannerWidgetView(entry: entry)
                .containerBackground(entry.appearance.background, for: .widget)
        }
        .configurationDisplayName("Planner")
        .description("Your tasks, grouped by when they're due.")
        .supportedFamilies([.systemMedium, .systemLarge, .systemExtraLarge])
    }
}

struct PlannerEntry: TimelineEntry {
    let date: Date
    /// nil when the task file couldn't be read.
    let tasks: [TodoTask]?
    var appearance = Appearance()
    var page = 0
    var collapsed: Set<TaskGroup> = []
}

struct PlannerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PlannerEntry {
        PlannerEntry(date: .now, tasks: Self.sampleTasks)
    }

    func getSnapshot(in context: Context, completion: @escaping (PlannerEntry) -> Void) {
        let tasks = context.isPreview ? Self.sampleTasks : try? TaskStore.shared.load()
        completion(PlannerEntry(date: .now, tasks: tasks, appearance: TaskStore.shared.loadAppearance()))
    }

    /// One entry for now and one for each coming midnight. Tasks are grouped relative
    /// to the entry's date, so Tomorrow becomes Today the moment the day changes.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PlannerEntry>) -> Void) {
        let now = Date.now
        let tasks = try? TaskStore.shared.load()
        let appearance = TaskStore.shared.loadAppearance()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let midnights = (1...3).compactMap { days in
            calendar.date(byAdding: .day, value: days, to: today).map(calendar.startOfDay(for:))
        }
        let page = TaskStore.shared.loadWidgetPage(family: context.family.rawValue, now: now)
        let collapsed = TaskStore.shared.loadWidgetCollapsedGroups()
        let entries = ([now] + midnights).map {
            PlannerEntry(
                date: $0, tasks: tasks, appearance: appearance,
                page: $0 == now ? page : 0, collapsed: collapsed
            )
        }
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
