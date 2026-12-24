import AppKit
import SwiftUI

/// The "…" menu: colors, font and completed tasks.
struct OptionsPopover: View {
    @EnvironmentObject private var model: PlannerModel
    @AppStorage("showsCompleted") private var showsCompleted = false
    @AppStorage(CompletionSound.isOnKey, store: CompletionSound.settings) private var playsSound = true
    @AppStorage(CompletionSound.choiceKey, store: CompletionSound.settings) private var sound = CompletionSound.standard
    @State private var isConfirmingClear = false

    var body: some View {
        let look = model.appearance

        VStack(alignment: .leading, spacing: 14) {
            swatches("Background", Theme.backgroundChoices, selected: look.background, setting: \.backgroundHex)
            swatches("Task bars", Theme.barChoices, selected: look.bar, setting: \.barHex)

            Divider()

            HStack {
                Text("Font")
                Spacer()
                Picker("Font", selection: Binding(
                    get: { look.family },
                    set: { model.appearance.fontFamily = $0 }
                )) {
                    ForEach(FontFamily.allCases) { Text($0.rawValue).tag($0) }
                }
                .labelsHidden()
                .fixedSize()
            }

            HStack(spacing: 10) {
                Text("Size")
                Slider(value: Binding(
                    get: { look.bodySize },
                    set: { model.appearance.fontSize = $0.rounded() }
                ), in: Theme.fontSizeRange)
                .accessibilityLabel("Font size")
                Text("\(Int(look.bodySize))")
                    .monospacedDigit()
                    .frame(width: 20, alignment: .trailing)
            }

            Divider()

            VStack(alignment: .leading, spacing: 3) {
                Toggle(isOn: $showsCompleted.animation(.snappy)) {
                    Text("Show completed tasks")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .toggleStyle(.switch)
                .controlSize(.small)
                Text("Only ones due today or later")
                    .font(.system(size: 11))
                    .foregroundStyle(look.onBackground.muted)
            }

            Toggle(isOn: $playsSound) {
                Text("Sound when a task is done")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)
            .controlSize(.small)
            .onChange(of: playsSound) { CompletionSound.play() } // Silent when switched off.

            HStack {
                Text("Sound")
                Spacer()
                Picker("Sound", selection: $sound) {
                    Section("Bells") {
                        ForEach(CompletionSound.bells) { Text($0.rawValue).tag($0) }
                    }
                    Section("From macOS") {
                        ForEach(CompletionSound.builtIn) { Text($0.rawValue).tag($0) }
                    }
                }
                .labelsHidden()
                .fixedSize()
                .onChange(of: sound) { CompletionSound.play() }
            }
            .disabled(!playsSound)
            .opacity(playsSound ? 1 : 0.5)

            Divider()

            if isConfirmingClear {
                Text("Delete all \(model.completedCount) completed tasks, including older ones? This can't be undone.")
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer()
                    Button("Cancel") { isConfirmingClear = false }
                        .buttonStyle(PillButtonStyle(fill: look.bar))
                    Button("Delete") {
                        model.clearCompleted()
                        isConfirmingClear = false
                    }
                    .buttonStyle(PillButtonStyle(fill: look.onBackground.overdue))
                }
            } else {
                HStack {
                    Button("Clear completed…") { isConfirmingClear = true }
                        .disabled(model.completedCount == 0)
                    Spacer()
                    Button("Reset look") { model.appearance = Appearance() }
                        .disabled(look == Appearance())
                }
                .buttonStyle(PillButtonStyle(fill: look.bar))
            }
        }
        .padding(18)
        .frame(width: 300)
        // Stays one size so the controls don't move while the font is being changed.
        .font(look.family.font(size: 13))
        .themed(look)
    }

    private func swatches(
        _ title: String,
        _ choices: [(name: String, color: Color)],
        selected: Color,
        setting: WritableKeyPath<Appearance, UInt32?>
    ) -> some View {
        let ring = model.appearance.onBackground.text
        let isCustom = !choices.contains { $0.color.hex == selected.hex }

        return VStack(alignment: .leading, spacing: 7) {
            Text(title)
            HStack(spacing: 9) {
                ForEach(choices, id: \.name) { choice in
                    Button {
                        model.appearance[keyPath: setting] = choice.color.hex
                    } label: {
                        swatch(choice.color, ring: ring, isSelected: choice.color.hex == selected.hex)
                    }
                    .help(choice.name)
                    .accessibilityLabel("\(title): \(choice.name)")
                }
                Button {
                    ColorPanel.shared.open(title: title, color: selected) { [weak model] color in
                        model?.appearance[keyPath: setting] = color.hex
                    }
                } label: {
                    swatch(
                        AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red], center: .center),
                        ring: ring, isSelected: isCustom
                    )
                }
                .help("Any color…")
                .accessibilityLabel("\(title): any color")
            }
            .buttonStyle(.plain)
        }
    }

    private func swatch(_ fill: some ShapeStyle, ring: Color, isSelected: Bool) -> some View {
        Circle()
            .fill(fill)
            .overlay(Circle().strokeBorder(ring.opacity(0.35), lineWidth: 1))
            .frame(width: 22, height: 22)
            .padding(2)
            .overlay(Circle().strokeBorder(isSelected ? ring : .clear, lineWidth: 2))
            .contentShape(Circle())
    }
}

/// The macOS color window. SwiftUI's own ColorPicker stops working once the popup it's
/// in closes, which happens as soon as the color window is clicked.
@MainActor
private final class ColorPanel: NSObject {
    static let shared = ColorPanel()

    private var onChange: ((Color) -> Void)?

    func open(title: String, color: Color, onChange: @escaping (Color) -> Void) {
        let panel = NSColorPanel.shared
        panel.setTarget(nil) // So that showing the current color doesn't count as picking it.
        panel.title = title
        panel.showsAlpha = false
        panel.color = NSColor(color)
        self.onChange = onChange
        panel.setTarget(self)
        panel.setAction(#selector(colorChanged))
        panel.makeKeyAndOrderFront(nil)
    }

    @objc private func colorChanged(_ panel: NSColorPanel) {
        onChange?(Color(nsColor: panel.color))
    }
}
