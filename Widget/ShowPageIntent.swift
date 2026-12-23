import AppIntents
import WidgetKit

/// Runs when an arrow is clicked on the widget. WidgetKit redraws the widget afterwards.
struct ShowPageIntent: AppIntent {
    static let title: LocalizedStringResource = "Show Page"
    static let isDiscoverable = false

    @Parameter(title: "Page")
    var page: Int

    @Parameter(title: "Widget Size")
    var family: Int

    init() {}

    init(page: Int, family: WidgetFamily) {
        self.page = page
        self.family = family.rawValue
    }

    func perform() async throws -> some IntentResult {
        try TaskStore.shared.saveWidgetPage(page, family: family)
        return .result()
    }
}
