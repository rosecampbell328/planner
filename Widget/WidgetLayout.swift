import CoreGraphics
import Foundation

/// Splits the tasks into pages that fit the widget. Widgets can't scroll, so the
/// arrows at the top move between these instead.
struct WidgetLayout {
    enum Line: Identifiable {
        case header(TaskGroup)
        case task(TodoTask, TaskGroup)

        var id: String {
            switch self {
            case .header(let group): "header-\(group.id)"
            case .task(let task, _): task.id.uuidString
            }
        }
    }

    static let headerHeight: CGFloat = 17
    static let barHeight: CGFloat = 24
    static let barGap: CGFloat = 3

    /// Each page holds up to `columnCount` columns of lines.
    let pages: [[[Line]]]

    init(sections: [TaskSection], columnCount: Int, height: CGFloat) {
        var columns: [[Line]] = [[]]
        var used: CGFloat = 0

        for section in sections {
            for (index, task) in section.tasks.enumerated() {
                // A header always comes with at least one task below it.
                var needsHeader = index == 0
                let needed = Self.barHeight + (needsHeader ? Self.headerHeight : 0)
                if used + needed > height, columns[columns.count - 1].isEmpty == false {
                    columns.append([])
                    used = 0
                    needsHeader = true // Repeat the header when a section continues.
                }
                if needsHeader {
                    columns[columns.count - 1].append(.header(section.group))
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
