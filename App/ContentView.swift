import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: PlannerModel
    @AppStorage("showsCompleted") private var showsCompleted = false
    @State private var isShowingOptions = false

    private var look: Appearance { model.appearance }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleBar
            if let message = model.errorMessage {
                errorBanner(message)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if model.sections.isEmpty {
                        emptyState
                    }
                    ForEach(model.sections) { section in
                        TaskSectionView(
                            title: section.group.title,
                            color: look.onBackground.color(for: section.group),
                            tasks: section.tasks
                        )
                    }
                    if showsCompleted, !model.upcomingCompletedTasks.isEmpty {
                        TaskSectionView(
                            title: "Completed",
                            color: look.onBackground.muted,
                            tasks: model.upcomingCompletedTasks
                        )
                    }
                }
                .padding([.horizontal, .bottom], 20)
            }
        }
        .frame(minWidth: 340, minHeight: 400)
        .themed(look)
        .sheet(item: $model.editor) { editor in
            TaskEditorSheet(editor: editor)
                .environmentObject(model)
        }
        .onOpenURL { url in
            if url.scheme == "planned", url.host() == "add" {
                model.startAdding()
            }
        }
    }

    private var titleBar: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Planner")
                    .font(look.title)
                Text(model.now, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(look.caption)
                    .foregroundStyle(look.onBackground.muted)
            }
            Spacer()
            iconButton("ellipsis.circle", label: "Options", help: "Colors, font and completed tasks") {
                isShowingOptions.toggle()
            }
            .popover(isPresented: $isShowingOptions, arrowEdge: .bottom) {
                OptionsPopover()
                    .environmentObject(model)
            }
            iconButton("plus.circle.fill", label: "New task", help: "New task (⌘N)") {
                model.startAdding()
            }
        }
        .padding(20)
    }

    private func iconButton(
        _ icon: String, label: String, help: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 26))
                .foregroundStyle(look.onBackground.accent)
        }
        .buttonStyle(.plain)
        .help(help)
        .accessibilityLabel(label)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 34))
                .foregroundStyle(look.onBackground.accent)
            Text("Nothing planned. Time for tea!")
                .foregroundStyle(look.onBackground.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    private func errorBanner(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(look.caption)
            .foregroundStyle(look.onBackground.overdue)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
    }
}
