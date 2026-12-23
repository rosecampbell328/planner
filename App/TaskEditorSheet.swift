import SwiftUI

/// What the sheet is open for.
enum TaskEditor: Identifiable {
    case new
    case edit(TodoTask)

    var id: String {
        switch self {
        case .new: "new"
        case .edit(let task): task.id.uuidString
        }
    }
}

/// The sheet for adding a task, or changing one's text and due date.
struct TaskEditorSheet: View {
    @EnvironmentObject private var model: PlannerModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isTitleFocused: Bool
    @State private var title: String
    @State private var dueDate: Date

    private let editor: TaskEditor
    private let quickPicks = [("Today", 0), ("Tomorrow", 1), ("Next week", 7)]

    init(editor: TaskEditor) {
        self.editor = editor
        switch editor {
        case .new:
            _title = State(initialValue: "")
            _dueDate = State(initialValue: Calendar.current.startOfDay(for: .now))
        case .edit(let task):
            _title = State(initialValue: task.title)
            _dueDate = State(initialValue: task.dueDate)
        }
    }

    private var isNew: Bool {
        if case .new = editor { true } else { false }
    }

    var body: some View {
        let look = model.appearance

        VStack(alignment: .leading, spacing: 16) {
            Text(isNew ? "New task" : "Edit task")
                .font(look.title)

            TextField("Title", text: $title, prompt: Text("What needs doing?").foregroundStyle(look.onBar.muted))
                .textFieldStyle(.plain)
                .focused($isTitleFocused)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .onBar(look)
                .onSubmit(save)

            HStack(spacing: 8) {
                ForEach(quickPicks, id: \.0) { name, days in
                    chip(name, date: day(daysFromNow: days))
                }
            }

            DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .frame(maxWidth: .infinity)

            if let message = model.errorMessage {
                Text(message)
                    .font(look.caption)
                    .foregroundStyle(look.onBackground.overdue)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .buttonStyle(PillButtonStyle(fill: look.bar))
                    .keyboardShortcut(.cancelAction)
                Button(isNew ? "Add task" : "Save", action: save)
                    .buttonStyle(PillButtonStyle(fill: look.onBackground.accent))
                    .keyboardShortcut(.defaultAction)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(22)
        .frame(width: 330 * max(1, look.scale))
        .themed(look)
        .onAppear { isTitleFocused = true }
    }

    private func chip(_ name: String, date: Date) -> some View {
        let isSelected = Calendar.current.isDate(dueDate, inSameDayAs: date)
        let look = model.appearance
        return Button(name) { dueDate = date }
            .buttonStyle(PillButtonStyle(fill: isSelected ? look.onBackground.accent : look.bar))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func day(daysFromNow days: Int) -> Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: .now)) ?? .now
    }

    private func save() {
        let saved = switch editor {
        case .new: model.add(title: title, dueDate: dueDate)
        case .edit(let task): model.edit(task, title: title, dueDate: dueDate)
        }
        if saved { dismiss() }
    }
}

/// Standard macOS buttons use the system accent color, so the app draws its own.
struct PillButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let fill: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .lineLimit(1)
            .padding(.horizontal, 13)
            .padding(.vertical, 6)
            .foregroundStyle(Palette(on: fill).text)
            .background(fill, in: Capsule())
            .opacity(!isEnabled ? 0.5 : configuration.isPressed ? 0.8 : 1)
    }
}
