import SwiftUI

struct CheckboxIcon: View {
    let isCompleted: Bool
    let color: Color

    var body: some View {
        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(color)
            .contentShape(Rectangle())
    }
}
