import SwiftUI

struct CheckboxIcon: View {
    let isCompleted: Bool
    var color: Color = Theme.accent

    var body: some View {
        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(color)
            .contentShape(Rectangle())
    }
}
