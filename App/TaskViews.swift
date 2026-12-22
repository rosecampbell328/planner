import SwiftUI

struct TaskSectionView: View {
    let section: TaskSection

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(section.group.title)
                .font(Theme.header)
                .foregroundStyle(Theme.color(for: section.group))
                .padding(.horizontal, 4)
            TaskCard(tasks: section.tasks) { TaskRow(task: $0, group: section.group) }
        }
    }
}

/// A rounded card with one row per task.
struct TaskCard<Row: View>: View {
    let tasks: [TodoTask]
    @ViewBuilder let row: (TodoTask) -> Row

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(tasks) { row($0) }
        }
        .padding(.vertical, 6)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}

struct TaskRow: View {
    @EnvironmentObject private var model: PlannerModel
    let task: TodoTask
    /// nil in the Completed section.
    var group: TaskGroup?

    var body: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.snappy) { model.setCompleted(!task.isCompleted, task) }
            } label: {
                CheckboxIcon(isCompleted: task.isCompleted, color: group.map(Theme.color(for:)) ?? Theme.muted)
                    .font(.system(size: 17))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Mark \(task.title) not done" : "Complete \(task.title)")

            Text(task.title)
                .strikethrough(task.isCompleted)
                .foregroundStyle(task.isCompleted ? Theme.muted : Theme.text)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let label = group?.dateLabel(for: task.dueDate, now: model.now) {
                Text(label)
                    .font(Theme.caption)
                    .foregroundStyle(group == .earlier ? Theme.overdue : Theme.muted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Delete", role: .destructive) {
                withAnimation(.snappy) { model.delete(task) }
            }
        }
    }
}
