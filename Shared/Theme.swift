import SwiftUI

/// The starting colors, fonts and corner radius for the app and the widget.
/// Colors and fonts picked in the app's "…" menu are used instead of these; see Appearance.swift.
enum Theme {
    // MARK: Colors
    static let background = Color(hex: 0x45393A)
    static let card = Color(hex: 0x54474A)
    static let text = Color(hex: 0xF7E7E1)
    static let muted = Color(hex: 0xB8A39D)
    static let accent = Color(hex: 0xD7AB97)
    static let overdue = Color(hex: 0xE8A3A0)

    /// Used in place of the colors above when the background or a task bar is light.
    static let darkText = Color(hex: 0x2E2526)
    static let darkMuted = Color(hex: 0x75635F)
    static let darkAccent = Color(hex: 0x9A5B45)
    static let darkOverdue = Color(hex: 0xB3403C)

    /// The swatches offered in the "…" menu.
    static let backgroundChoices: [(name: String, color: Color)] = [
        ("Cocoa", background), ("Midnight", Color(hex: 0x2F3542)), ("Forest", Color(hex: 0x37463E)),
        ("Mint", Color(hex: 0xDAF0EE)), ("Blush", Color(hex: 0xF6E1DD)), ("Lavender", Color(hex: 0xE6E0F2)),
        ("Cream", Color(hex: 0xF7F0E3)),
    ]
    static let barChoices: [(name: String, color: Color)] = [
        ("Cocoa", card), ("Slate", Color(hex: 0x434B5C)), ("Moss", Color(hex: 0x4A5C52)),
        ("Seafoam", Color(hex: 0xC5E0DD)), ("Rose", Color(hex: 0xEBC8C2)), ("Lilac", Color(hex: 0xD3C8E8)),
        ("White", Color(hex: 0xFFFFFF)),
    ]

    // MARK: Fonts
    static let fontFamily = FontFamily.serif
    /// The size of a task's title. Everything else in the app scales with it.
    static let fontSize: Double = 14
    static let fontSizeRange: ClosedRange<Double> = 11...22

    // MARK: Shape
    static let controlRadius: CGFloat = 10
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
