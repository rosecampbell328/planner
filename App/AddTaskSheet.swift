import SwiftUI

struct AddTaskSheet: View {
    @EnvironmentObject private var model: PlannerModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isTitleFocused: Bool
    @State private var title = ""
    @State private var dueDate = Calendar.current.startOfDay(for: .now)

    private let quickPicks = [("Today", 0), ("Tomorrow", 1), ("Next week", 7)]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("New task")
                .font(Theme.title)

            TextField("Title", text: $title, prompt: Text("What needs doing?").foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .focused($isTitleFocused)
                .themedField()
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
                    .font(Theme.caption)
                    .foregroundStyle(Theme.overdue)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .buttonStyle(PillButtonStyle(fill: Theme.card, label: Theme.text))
                    .keyboardShortcut(.cancelAction)
                Button("Add task", action: save)
                    .buttonStyle(PillButtonStyle(fill: Theme.accent, label: Theme.background))
                    .keyboardShortcut(.defaultAction)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(22)
        .frame(width: 320)
        .background(Theme.background)
        .foregroundStyle(Theme.text)
        .font(Theme.body)
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .onAppear { isTitleFocused = true }
    }

    private func chip(_ name: String, date: Date) -> some View {
        let isSelected = Calendar.current.isDate(dueDate, inSameDayAs: date)
        return Button(name) { dueDate = date }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(isSelected ? Theme.background : Theme.text)
            .background(isSelected ? Theme.accent : Theme.card, in: Capsule())
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func day(daysFromNow days: Int) -> Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: .now)) ?? .now
    }

    private func save() {
        if model.add(title: title, dueDate: dueDate) {
            dismiss()
        }
    }
}

/// Standard macOS buttons use the system accent color, so the sheet draws its own.
private struct PillButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let fill: Color
    let label: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .foregroundStyle(label)
            .background(fill, in: Capsule())
            .opacity(!isEnabled ? 0.5 : configuration.isPressed ? 0.8 : 1)
    }
}

extension View {
    func themedField() -> some View {
        padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous))
    }
}
