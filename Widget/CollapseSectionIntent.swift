import AppIntents

/// Runs when a section's name is clicked on the widget. WidgetKit redraws the widget afterwards.
struct CollapseSectionIntent: AppIntent {
    static let title: LocalizedStringResource = "Open or Close Section"
    static let isDiscoverable = false

    @Parameter(title: "Section")
    var group: Int

    @Parameter(title: "Closed")
    var collapsed: Bool

    init() {}

    init(group: TaskGroup, collapsed: Bool) {
        self.group = group.rawValue
        self.collapsed = collapsed
    }

    func perform() async throws -> some IntentResult {
        if let group = TaskGroup(rawValue: group) {
            try TaskStore.shared.setWidgetGroup(group, collapsed: collapsed)
        }
        return .result()
    }
}
