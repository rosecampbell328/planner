import Foundation

/// The sections of the "Planner" list, in display order.
enum TaskGroup: Int, CaseIterable, Identifiable {
    case earlier, today, tomorrow, thisWeek, later

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .earlier: "Earlier"
        case .today: "Today"
        case .tomorrow: "Tomorrow"
        case .thisWeek: "This week"
        case .later: "Later"
        }
    }

    init(dueDate: Date, now: Date, calendar: Calendar = .current) {
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: dueDate)
        ).day ?? 0

        switch days {
        case ..<0: self = .earlier
        case 0: self = .today
        case 1: self = .tomorrow
        case 2...6: self = .thisWeek
        default: self = .later
        }
    }

    /// The due date shown under a task in the app.
    func dueText(for date: Date, now: Date) -> String {
        switch self {
        case .today, .tomorrow:
            return title
        case .earlier, .thisWeek, .later:
            let sameYear = Calendar.current.isDate(date, equalTo: now, toGranularity: .year)
            let style = Date.FormatStyle.dateTime.weekday(.abbreviated).month(.abbreviated).day()
            return date.formatted(sameYear ? style : style.year())
        }
    }

    /// The date shown beside a task on the widget, or nil where the section already says it.
    func dateLabel(for date: Date, now: Date) -> String? {
        switch self {
        case .today, .tomorrow:
            return nil
        case .thisWeek:
            return date.formatted(.dateTime.weekday(.abbreviated))
        case .earlier, .later:
            let sameYear = Calendar.current.isDate(date, equalTo: now, toGranularity: .year)
            let style = Date.FormatStyle.dateTime.month(.abbreviated).day()
            return date.formatted(sameYear ? style : style.year())
        }
    }
}

struct TaskSection: Identifiable, Hashable {
    let group: TaskGroup
    let tasks: [TodoTask]

    var id: Int { group.id }
}

extension Array where Element == TodoTask {
    /// Open tasks in their sections, soonest first. Empty sections are left out.
    func planned(now: Date) -> [TaskSection] {
        let open = filter { !$0.isCompleted }
        let byGroup = Dictionary(grouping: open) { TaskGroup(dueDate: $0.dueDate, now: now) }
        return TaskGroup.allCases.compactMap { group in
            guard let tasks = byGroup[group] else { return nil }
            return TaskSection(group: group, tasks: tasks.sorted {
                ($0.dueDate, $0.title.localizedLowercase, $0.id.uuidString)
                    < ($1.dueDate, $1.title.localizedLowercase, $1.id.uuidString)
            })
        }
    }
}
