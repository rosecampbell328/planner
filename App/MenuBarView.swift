import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var model: PlannerModel
    @Environment(\.openWindow) private var openWindow
    @FocusState private var isFieldFocused: Bool
    @State private var title = ""

    private var look: Appearance { model.appearance }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("New task", text: $title, prompt: Text("Add a task for today").foregroundStyle(look.onBar.muted))
                .textFieldStyle(.plain)
                .focused($isFieldFocused)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .onBar(look)
                .onSubmit {
                    if model.add(title: title, dueDate: .now) { title = "" }
                }

            if let message = model.errorMessage {
                Text(message)
                    .font(look.caption)
                    .foregroundStyle(look.onBackground.overdue)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("Today")
                .font(look.header)
                .foregroundStyle(look.onBackground.accent)
                .padding(.horizontal, 4)

            if model.todaysTasks.isEmpty {
                Text("Nothing due today.")
                    .foregroundStyle(look.onBackground.muted)
                    .padding(.horizontal, 4)
            } else {
                // Scroll only once the list is too tall to show whole.
                ViewThatFits(in: .vertical) {
                    TaskBars(tasks: model.todaysTasks)
                    ScrollView { TaskBars(tasks: model.todaysTasks) }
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
            .font(look.caption)
            .foregroundStyle(look.onBackground.muted)
            .padding(.horizontal, 4)
        }
        .padding(14)
        .frame(width: 290 * max(1, look.scale))
        .themed(look)
        .onAppear { isFieldFocused = true }
    }
}
