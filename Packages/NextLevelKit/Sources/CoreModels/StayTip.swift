import Foundation

/// Information-only suggestion for staying close to an early or distant meeting point.
public struct StayTip: Hashable, Codable, Sendable {
    public let areaName: LocalizedText
    public let reason: LocalizedText
    public let travelMinutesToMeetingPoint: Int

    public init(areaName: LocalizedText, reason: LocalizedText, travelMinutesToMeetingPoint: Int) {
        self.areaName = areaName
        self.reason = reason
        self.travelMinutesToMeetingPoint = max(travelMinutesToMeetingPoint, 0)
    }
}

/// Decides when a stay tip is worth showing: only when getting there on the day is hard.
public enum StayAdvice {
    /// Starts before this are too early for public transport from anywhere.
    public static let earlyStartTime = "07:00"
    /// Leaving the base city earlier than this is not reasonable on the day.
    public static let earliestComfortableDeparture = "06:30"

    public static func shouldSuggest(for experience: Experience, from city: BaseCity) -> Bool {
        // "HH:mm" strings are zero-padded, so string order is time order.
        guard experience.stayTip != nil, let firstStart = experience.startTimes.min() else { return false }
        let start = minutes(firstStart)
        if start < minutes(earlyStartTime) { return true }

        guard let travel = experience.travel(from: city) else { return false }
        // Not run from the visitor's city: they are far away and should arrive the day before.
        if travel.city != city { return true }
        return start - travel.minutes < minutes(earliestComfortableDeparture)
    }

    private static func minutes(_ time: String) -> Int {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        return (parts.first ?? 0) * 60 + (parts.count > 1 ? parts[1] : 0)
    }
}
