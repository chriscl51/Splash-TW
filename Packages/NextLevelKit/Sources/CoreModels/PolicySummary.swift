import Foundation

/// The policy facts that apply to a selected departure and can be retained on its ticket.
public struct PolicySummary: Hashable, Codable, Sendable {
    public let freeCancellationUntil: Date?
    public let weatherNote: LocalizedText?

    public init(freeCancellationUntil: Date?, weatherNote: LocalizedText?) {
        self.freeCancellationUntil = freeCancellationUntil
        self.weatherNote = weatherNote
    }

    public static func make(for experience: Experience, day: Date, now: Date = Date()) -> PolicySummary {
        let calendar = TaipeiTime.calendar
        let freeTier = experience.refundPolicy?.tiers.first(where: { $0.refundPercent == 100 })
        let deadline = freeTier.flatMap {
            calendar.date(byAdding: .day, value: -$0.daysBefore, to: calendar.startOfDay(for: day))
        }.flatMap { $0 >= calendar.startOfDay(for: now) ? $0 : nil }

        return PolicySummary(
            freeCancellationUntil: deadline,
            weatherNote: experience.weatherPolicy?.note
        )
    }
}
