import AppKit
import SwiftUI

/// What was picked in the app's "…" menu. Anything left nil follows Theme.swift.
struct Appearance: Codable, Equatable {
    var backgroundHex: UInt32?
    var barHex: UInt32?
    var fontFamily: FontFamily?
    var fontSize: Double?

    var background: Color { backgroundHex.map(Color.init(hex:)) ?? Theme.background }
    var bar: Color { barHex.map(Color.init(hex:)) ?? Theme.card }
    var family: FontFamily { fontFamily ?? Theme.fontFamily }
    var bodySize: Double { fontSize ?? Theme.fontSize }

    var onBackground: Palette { Palette(on: background) }
    var onBar: Palette { Palette(on: bar) }

    /// How much bigger than standard the text is, for things that grow with it.
    var scale: Double { bodySize / Theme.fontSize }

    var title: Font { family.font(size: bodySize * 1.65, weight: .semibold) }
    var header: Font { family.font(size: bodySize * 0.95, weight: .semibold) }
    var body: Font { family.font(size: bodySize) }
    var caption: Font { family.font(size: bodySize * 0.82) }
}

enum FontFamily: String, Codable, CaseIterable, Identifiable {
    case serif = "Serif"
    case rounded = "Rounded"
    case standard = "Standard"
    case monospaced = "Monospaced"
    case avenir = "Avenir Next"
    case baskerville = "Baskerville"
    case futura = "Futura"
    case georgia = "Georgia"
    case noteworthy = "Noteworthy"
    case typewriter = "American Typewriter"

    var id: String { rawValue }

    func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch self {
        case .serif: .system(size: size, weight: weight, design: .serif)
        case .rounded: .system(size: size, weight: weight, design: .rounded)
        case .standard: .system(size: size, weight: weight)
        case .monospaced: .system(size: size, weight: weight, design: .monospaced)
        default: .custom(rawValue, fixedSize: size).weight(weight) // Fonts that come with macOS.
        }
    }
}

/// Text colors that stay readable on whatever color they're drawn on.
struct Palette {
    let isLight: Bool
    let text: Color
    let muted: Color
    let accent: Color
    let overdue: Color

    init(on surface: Color) {
        let light = surface.contrast(with: Theme.darkText) > surface.contrast(with: Theme.text)
        let text = light ? Theme.darkText : Theme.text

        /// Moves a color toward the text color until it stands out enough.
        func readable(_ color: Color) -> Color {
            for step in 0..<4 {
                let mixed = color.mixed(with: text, amount: Double(step) / 4)
                if mixed.contrast(with: surface) >= 3 { return mixed }
            }
            return text
        }

        isLight = light
        self.text = text
        muted = readable(light ? Theme.darkMuted : Theme.muted)
        accent = readable(light ? Theme.darkAccent : Theme.accent)
        overdue = readable(light ? Theme.darkOverdue : Theme.overdue)
    }

    func color(for group: TaskGroup) -> Color {
        group == .earlier ? overdue : accent
    }
}

extension Color {
    /// 0xRRGGBB, ignoring transparency.
    var hex: UInt32 {
        components.reduce(0) { $0 << 8 | UInt32(($1 * 255).rounded()) }
    }

    /// Red, green and blue, each from 0 to 1.
    private var components: [Double] {
        guard let color = NSColor(self).usingColorSpace(.sRGB) else { return [0, 0, 0] }
        return [color.redComponent, color.greenComponent, color.blueComponent].map { min(max($0, 0), 1) }
    }

    func mixed(with other: Color, amount: Double) -> Color {
        let mix = zip(components, other.components).map { $0 + ($1 - $0) * amount }
        return Color(.sRGB, red: mix[0], green: mix[1], blue: mix[2])
    }

    /// The WCAG contrast ratio, from 1 (identical) to 21 (black on white).
    func contrast(with other: Color) -> Double {
        let (a, b) = (luminance, other.luminance)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private var luminance: Double {
        let linear = components.map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }
}

// MARK: - Using it in views

private struct AppearanceKey: EnvironmentKey {
    static let defaultValue = Appearance()
}

extension EnvironmentValues {
    var appearance: Appearance {
        get { self[AppearanceKey.self] }
        set { self[AppearanceKey.self] = newValue }
    }
}

extension View {
    /// Gives a window, sheet or popup the chosen background, text color and font.
    func themed(_ appearance: Appearance) -> some View {
        background(appearance.background)
            .foregroundStyle(appearance.onBackground.text)
            .font(appearance.body)
            .tint(appearance.onBackground.accent)
            .environment(\.appearance, appearance)
            .preferredColorScheme(appearance.onBackground.isLight ? .light : .dark)
    }

    /// Puts a task or text field on its own bar.
    func onBar(_ appearance: Appearance) -> some View {
        foregroundStyle(appearance.onBar.text)
            .background(
                appearance.bar.shadow(.drop(color: .black.opacity(0.18), radius: 1.5, y: 1)),
                in: RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
            )
    }
}
