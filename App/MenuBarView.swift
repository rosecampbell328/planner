import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var model: PlannerModel
    @Environment(\.openWindow) private var openWindow
    @FocusState private var isFieldFocused: Bool
    @State private var title = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("New task", text: $title, prompt: Text("Add a task for today").foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .focused($isFieldFocused)
                .themedField()
                .onSubmit {
                    if model.add(title: title, dueDate: .now) { title = "" }
                }

            if let message = model.errorMessage {
                Text(message)
                    .font(Theme.caption)
                    .foregroundStyle(Theme.overdue)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("Today")
                .font(Theme.header)
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 4)

            if model.todaysTasks.isEmpty {
                Text("Nothing due today.")
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 4)
            } else {
                // Scroll only once the list is too tall to show whole.
                ViewThatFits(in: .vertical) {
                    todayCard
                    ScrollView { todayCard }
                }
                .frame(maxHeight: 320)
            }

            HStack {
                Button("Open Planner") {
                    openWindow(id: PlannerApp.mainWindowID)
                    NSApp.activate()
                }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
            }
            .buttonStyle(.plain)
            .font(Theme.caption)
            .foregroundStyle(Theme.muted)
            .padding(.horizontal, 4)
        }
        .padding(14)
        .frame(width: 290)
        .background(Theme.background)
        .foregroundStyle(Theme.text)
        .font(Theme.body)
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .onAppear { isFieldFocused = true }
    }

    private var todayCard: some View {
        TaskCard(tasks: model.todaysTasks) { TaskRow(task: $0, group: .today) }
    }
}
