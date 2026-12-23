import AppIntents
import SwiftUI
import WidgetKit

struct PlannerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: PlannerEntry

    private static let titleHeight: CGFloat = 22
    private static let titleGap: CGFloat = 3

    /// False when macOS draws widgets tinted, clear or faded. It then replaces the
    /// background and flattens the colors, so solid bars would hide their text.
    private var isFullColor: Bool { renderingMode == .fullColor }

    private var palette: Palette { isFullColor ? entry.appearance.onBackground : Palette(on: .black) }
    private var barPalette: Palette { isFullColor ? entry.appearance.onBar : Palette(on: .black) }
    private var barColor: Color { isFullColor ? entry.appearance.bar : .white.opacity(0.15) }

    // Sizes are fixed here, whatever the app's font size, so rows always fit.
    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        entry.appearance.family.font(size: size, weight: weight)
    }

    var body: some View {
        GeometryReader { proxy in
            let sections = entry.tasks?.planned(now: entry.date) ?? []
            let pages = WidgetLayout(
                sections: sections,
                collapsed: entry.collapsed,
                columnCount: family == .systemExtraLarge ? 2 : 1,
                height: proxy.size.height - Self.titleHeight - Self.titleGap
            ).pages
            // Finishing tasks can leave fewer pages than there were.
            let page = min(max(entry.page, 0), pages.count - 1)

            VStack(alignment: .leading, spacing: Self.titleGap) {
                titleBar(page: page, pageCount: pages.count)
                    .frame(height: Self.titleHeight)
                Group {
                    if entry.tasks == nil {
                        message("Couldn't load your tasks. Open Planner to see why.", icon: "exclamationmark.triangle")
                    } else if sections.isEmpty {
                        message("All done. Time for tea!", icon: "cup.and.saucer.fill")
                    } else {
                        list(pages[page])
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .foregroundStyle(palette.text)
    }

    private func titleBar(page: Int, pageCount: Int) -> some View {
        HStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Planner")
                    .font(font(16, .semibold))
                    .layoutPriority(1)
                Text(entry.date, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                    .font(font(11))
                    .foregroundStyle(palette.muted)
            }
            Spacer(minLength: 0)
            if pageCount > 1 {
                HStack(spacing: 2) {
                    arrow("chevron.up", label: "Previous page", to: page - 1, pageCount: pageCount)
                    Text("\(page + 1)/\(pageCount)")
                        .font(font(11))
                        .monospacedDigit()
                        .foregroundStyle(palette.muted)
                        .accessibilityLabel("Page \(page + 1) of \(pageCount)")
                    arrow("chevron.down", label: "Next page", to: page + 1, pageCount: pageCount)
                }
                .fixedSize()
            }
            Link(destination: URL(string: "planned://add")!) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(palette.accent)
            }
            .accessibilityLabel("New task")
        }
        .lineLimit(1)
    }

    private func arrow(_ icon: String, label: String, to page: Int, pageCount: Int) -> some View {
        let isAvailable = (0..<pageCount).contains(page)
        return Button(intent: ShowPageIntent(page: page, family: family)) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(palette.accent)
                .frame(width: 24, height: Self.titleHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isAvailable)
        .opacity(isAvailable ? 1 : 0.35)
        .accessibilityLabel(label)
    }

    private func list(_ columns: [[WidgetLayout.Line]]) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ForEach(columns.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(columns[index]) { line in
                        switch line {
                        case .header(let section, let isCollapsed): header(section, isCollapsed: isCollapsed)
                        case .task(let task, let group): row(task, in: group)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            if family == .systemExtraLarge, columns.count == 1 {
                Color.clear // Keeps a lone column at half width.
            }
        }
    }

    private func header(_ section: TaskSection, isCollapsed: Bool) -> some View {
        Button(intent: CollapseSectionIntent(group: section.group, collapsed: !isCollapsed)) {
            HStack(spacing: 5) {
                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                    .font(.system(size: 8, weight: .bold))
                    .frame(width: 9)
                Text(section.group.title)
                Text("\(section.tasks.count)")
                    .monospacedDigit()
            }
            .font(font(11, .semibold))
            .foregroundStyle(palette.color(for: section.group))
            .padding(.bottom, 2)
            .padding(.trailing, 12)
            .frame(height: WidgetLayout.headerHeight, alignment: .bottom)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(section.group.title), \(section.tasks.count)")
        .accessibilityValue(isCollapsed ? "Closed" : "Open")
    }

    private func row(_ task: TodoTask, in group: TaskGroup) -> some View {
        HStack(spacing: 7) {
            Button(intent: CompleteTaskIntent(taskID: task.id)) {
                CheckboxIcon(isCompleted: false, color: barPalette.color(for: group))
                    .font(.system(size: 14))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Complete \(task.title)")

            Text(task.title)
                .font(font(13))
                .foregroundStyle(barPalette.text)

            Spacer(minLength: 4)

            if let label = group.dateLabel(for: task.dueDate, now: entry.date) {
                Text(label)
                    .font(font(11))
                    .foregroundStyle(group == .earlier ? barPalette.overdue : barPalette.muted)
                    .layoutPriority(1)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 8)
        .frame(height: WidgetLayout.barHeight)
        .background(
            barColor.shadow(.drop(color: .black.opacity(isFullColor ? 0.15 : 0), radius: 1, y: 0.5)),
            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
        )
        .padding(.bottom, WidgetLayout.barGap)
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
