import CoreGraphics
import Foundation

/// Splits the tasks into pages that fit the widget. Widgets can't scroll, so the
/// arrows at the top move between these instead.
struct WidgetLayout {
    enum Line: Identifiable {
        case header(TaskSection, isCollapsed: Bool)
        case task(TodoTask, TaskGroup)

        var id: String {
            switch self {
            case .header(let section, _): "header-\(section.id)"
            case .task(let task, _): task.id.uuidString
            }
        }
    }

    static let headerHeight: CGFloat = 17
    static let barHeight: CGFloat = 24
    static let barGap: CGFloat = 3

    /// Each page holds up to `columnCount` columns of lines.
    let pages: [[[Line]]]

    init(sections: [TaskSection], collapsed: Set<TaskGroup> = [], columnCount: Int, height: CGFloat) {
        var columns: [[Line]] = [[]]
        var used: CGFloat = 0

        for section in sections {
            if collapsed.contains(section.group) {
                if used + Self.headerHeight > height, !columns[columns.count - 1].isEmpty {
                    columns.append([])
                    used = 0
                }
                columns[columns.count - 1].append(.header(section, isCollapsed: true))
                used += Self.headerHeight
                continue
            }
            for (index, task) in section.tasks.enumerated() {
                // An open section's header always comes with at least one task below it.
                var needsHeader = index == 0
                let needed = Self.barHeight + (needsHeader ? Self.headerHeight : 0)
                if used + needed > height, !columns[columns.count - 1].isEmpty {
                    columns.append([])
                    used = 0
                    needsHeader = true // Repeat the header when a section continues.
                }
                if needsHeader {
                    columns[columns.count - 1].append(.header(section, isCollapsed: false))
                    used += Self.headerHeight
                }
                columns[columns.count - 1].append(.task(task, section.group))
                used += Self.barHeight + Self.barGap
            }
        }

        pages = stride(from: 0, to: columns.count, by: columnCount).map {
            Array(columns[$0..<min($0 + columnCount, columns.count)])
        }
    }
}
