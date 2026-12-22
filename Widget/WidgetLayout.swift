import CoreGraphics
import Foundation

/// Works out which tasks fit in the widget, column by column.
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

    static let headerHeight: CGFloat = 20
    static let taskHeight: CGFloat = 21
    static let moreHeight: CGFloat = 16

    private(set) var columns: [[Line]]
    private(set) var hiddenCount: Int

    init(sections: [TaskSection], columnCount: Int, height: CGFloat) {
        self.init(sections: sections, columnCount: columnCount, height: height, lastColumnHeight: height)
        if hiddenCount > 0 {
            // Fill it again, this time leaving room for "+N more".
            self.init(sections: sections, columnCount: columnCount, height: height,
                      lastColumnHeight: height - Self.moreHeight)
        }
    }

    private init(sections: [TaskSection], columnCount: Int, height: CGFloat, lastColumnHeight: CGFloat) {
        var columns: [[Line]] = [[]]
        var used: CGFloat = 0
        var shown = 0

        func fits(_ extra: CGFloat) -> Bool {
            used + extra <= (columns.count == columnCount ? lastColumnHeight : height)
        }

        fill: for section in sections {
            for (index, task) in section.tasks.enumerated() {
                // A header always comes with at least one task below it.
                var needsHeader = index == 0
                if !fits(Self.taskHeight + (needsHeader ? Self.headerHeight : 0)) {
                    guard columns.count < columnCount else { break fill }
                    columns.append([])
                    used = 0
                    needsHeader = true // Repeat the header when a section continues.
                    guard fits(Self.taskHeight + Self.headerHeight) else { break fill }
                }
                if needsHeader {
                    columns[columns.count - 1].append(.header(section.group))
                    used += Self.headerHeight
                }
                columns[columns.count - 1].append(.task(task, section.group))
                used += Self.taskHeight
                shown += 1
            }
        }

        self.columns = columns
        hiddenCount = sections.reduce(0) { $0 + $1.tasks.count } - shown
    }
}
