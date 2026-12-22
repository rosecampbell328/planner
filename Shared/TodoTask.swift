import Foundation

/// One to-do. (Named `TodoTask` because `Task` belongs to Swift concurrency.)
struct TodoTask: Identifiable, Hashable, Codable {
    let id: UUID
    var title: String
    /// Midnight, local time, of the day the task is due.
    var dueDate: Date
    var completedAt: Date?

    var isCompleted: Bool { completedAt != nil }

    init(id: UUID = UUID(), title: String, dueDate: Date, completedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.dueDate = Calendar.current.startOfDay(for: dueDate)
        self.completedAt = completedAt
    }

    // MARK: Codable

    // The due date is saved as a plain day ("2025-03-14") rather than a moment
    // in time, so a task stays on its day when the Mac changes time zone.

    private enum CodingKeys: String, CodingKey {
        case id, title, dueDate, completedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)

        let day = try container.decode(String.self, forKey: .dueDate)
        guard let date = Self.date(fromDay: day) else {
            throw DecodingError.dataCorruptedError(
                forKey: .dueDate, in: container,
                debugDescription: "Expected a yyyy-MM-dd day, found \"\(day)\""
            )
        }
        dueDate = date
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(Self.day(from: dueDate), forKey: .dueDate)
        try container.encodeIfPresent(completedAt, forKey: .completedAt)
    }

    private static func day(from date: Date) -> String {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    private static func date(fromDay day: String) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        let calendar = Calendar(identifier: .gregorian)
        return calendar
            .date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
            .map(calendar.startOfDay(for:))
    }
}
