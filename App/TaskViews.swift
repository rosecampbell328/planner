import SwiftUI

/// A section heading with one bar per task. Clicking the heading closes or opens the section.
struct TaskSectionView: View {
    @Environment(\.appearance) private var look
    @AppStorage private var isCollapsed: Bool
    private let title: String
    private let color: Color
    private let tasks: [TodoTask]

    init(title: String, color: Color, tasks: [TodoTask]) {
        self.title = title
        self.color = color
        self.tasks = tasks
        // Each section remembers whether it was closed.
        _isCollapsed = AppStorage(wrappedValue: false, "collapsed-\(title)")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.snappy) { isCollapsed.toggle() }
            } label: {
                heading
            }
            .buttonStyle(.plain)
            .help(isCollapsed ? "Show these tasks" : "Hide these tasks")
            .accessibilityLabel("\(title), \(tasks.count)")
            .accessibilityValue(isCollapsed ? "Closed" : "Open")

            if !isCollapsed {
                TaskBars(tasks: tasks)
            }
        }
    }

    private var heading: some View {
        HStack(spacing: 7) {
            Image(systemName: "chevron.right")
                .font(.system(size: look.bodySize * 0.7, weight: .bold))
                .rotationEffect(.degrees(isCollapsed ? 0 : 90))
            Text(title)
            Text("\(tasks.count)")
                .monospacedDigit()
        }
        .font(look.header)
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(look.onBackground.text.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
        .contentShape(Rectangle())
    }
}

struct TaskBars: View {
    let tasks: [TodoTask]

    var body: some View {
        LazyVStack(spacing: 6) {
            ForEach(tasks) { TaskRow(task: $0) }
        }
    }
}

struct TaskRow: View {
    @EnvironmentObject private var model: PlannerModel
    @Environment(\.appearance) private var look
    @Environment(\.openWindow) private var openWindow
    let task: TodoTask

    var body: some View {
        let group = TaskGroup(dueDate: task.dueDate, now: model.now)
        let palette = look.onBar
        let checkboxColor = task.isCompleted ? palette.muted : palette.color(for: group)

        HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) { model.setCompleted(!task.isCompleted, task) }
            } label: {
                CheckboxIcon(isCompleted: task.isCompleted, color: checkboxColor)
                    .font(.system(size: look.bodySize * 1.35))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Mark \(task.title) not done" : "Complete \(task.title)")

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(look.body)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? palette.muted : palette.text)
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                    Text(group.dueText(for: task.dueDate, now: model.now))
                }
                .font(look.caption)
                .foregroundStyle(dueColor(group, palette))
                .accessibilityElement(children: .combine)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .onBar(look)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Edit…") {
                // The sheet lives in the main window, which may be closed if this is the menu bar.
                openWindow(id: PlannerApp.mainWindowID)
                NSApp.activate()
                model.editor = .edit(task)
            }
            Button("Delete", role: .destructive) {
                withAnimation(.snappy) { model.delete(task) }
            }
        }
    }

    private func dueColor(_ group: TaskGroup, _ palette: Palette) -> Color {
        if task.isCompleted { return palette.muted }
        switch group {
        case .earlier: return palette.overdue
        case .today: return palette.accent
        default: return palette.muted
        }
    }
}
