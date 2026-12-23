import AppIntents
import SwiftUI
import WidgetKit

struct PlannerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PlannerEntry

    private var palette: Palette { entry.appearance.onBackground }

    // Sizes are fixed here, whatever the app's font size, so rows always fit.
    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        entry.appearance.family.font(size: size, weight: weight)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            titleBar
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .foregroundStyle(palette.text)
    }

    private var titleBar: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("Planner")
                .font(font(16, .semibold))
            Text(entry.date, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                .font(font(11))
                .foregroundStyle(palette.muted)
            Spacer()
            Link(destination: URL(string: "planned://add")!) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(palette.accent)
            }
            .accessibilityLabel("New task")
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private var content: some View {
        if let tasks = entry.tasks {
            let sections = tasks.planned(now: entry.date)
            if sections.isEmpty {
                message("All done. Time for tea!", icon: "cup.and.saucer.fill")
            } else {
                GeometryReader { proxy in
                    list(WidgetLayout(
                        sections: sections,
                        columnCount: family == .systemExtraLarge ? 2 : 1,
                        height: proxy.size.height
                    ))
                }
            }
        } else {
            message("Couldn't load your tasks. Open Planner to see why.", icon: "exclamationmark.triangle")
        }
    }

    private func list(_ layout: WidgetLayout) -> some View {
        HStack(alignment: .top, spacing: 24) {
            ForEach(layout.columns.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(layout.columns[index]) { line in
                        switch line {
                        case .header(let group): header(group)
                        case .task(let task, let group): row(task, in: group)
                        }
                    }
                    if index == layout.columns.count - 1, layout.hiddenCount > 0 {
                        Text("+\(layout.hiddenCount) more")
                            .font(font(11))
                            .foregroundStyle(palette.muted)
                            .frame(height: WidgetLayout.moreHeight, alignment: .bottom)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
    }

    private func header(_ group: TaskGroup) -> some View {
        Text(group.title)
            .font(font(11, .semibold))
            .foregroundStyle(palette.color(for: group))
            .padding(.bottom, 2)
            .frame(height: WidgetLayout.headerHeight, alignment: .bottom)
    }

    private func row(_ task: TodoTask, in group: TaskGroup) -> some View {
        HStack(spacing: 7) {
            Button(intent: CompleteTaskIntent(taskID: task.id)) {
                CheckboxIcon(isCompleted: false, color: palette.color(for: group))
                    .font(.system(size: 14))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Complete \(task.title)")

            Text(task.title)
                .font(font(13))

            Spacer(minLength: 4)

            if let label = group.dateLabel(for: task.dueDate, now: entry.date) {
                Text(label)
                    .font(font(11))
                    .foregroundStyle(group == .earlier ? palette.overdue : palette.muted)
                    .layoutPriority(1)
            }
        }
        .lineLimit(1)
        .frame(height: WidgetLayout.taskHeight)
    }

    private func message(_ text: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(palette.accent)
            Text(text)
                .font(font(13))
                .foregroundStyle(palette.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
