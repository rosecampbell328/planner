import SwiftUI

/// Every color, font and corner radius in the app and the widget lives here.
enum Theme {
    // MARK: Colors
    static let background = Color(hex: 0x45393A)
    static let card = Color(hex: 0x54474A)
    static let text = Color(hex: 0xF7E7E1)
    static let muted = Color(hex: 0xB8A39D)
    static let accent = Color(hex: 0xD7AB97)
    static let overdue = Color(hex: 0xE8A3A0)

    // MARK: Fonts
    static let design: Font.Design = .serif

    static let title = Font.system(.title, design: design).weight(.semibold)
    static let header = Font.system(.headline, design: design)
    static let body = Font.system(.body, design: design)
    static let caption = Font.system(.caption, design: design)

    // The widget uses fixed sizes so its rows always fit the space it is given.
    static let widgetTitle = Font.system(size: 16, weight: .semibold, design: design)
    static let widgetHeader = Font.system(size: 11, weight: .semibold, design: design)
    static let widgetBody = Font.system(size: 13, design: design)
    static let widgetCaption = Font.system(size: 11, design: design)

    // MARK: Shape
    static let cardRadius: CGFloat = 16
    static let controlRadius: CGFloat = 10

    static func color(for group: TaskGroup) -> Color {
        group == .earlier ? overdue : accent
    }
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
