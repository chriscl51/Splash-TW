import Foundation

/// Orders experiences: in season for the relevant days first, out of season last,
/// and the chosen sort inside each group. Stable: ties keep the original order.
public enum ExperienceSorter {
    /// - Parameters:
    ///   - relevantDays: The chosen date's days; nil means today's month in Asia/Taipei.
    ///   - nextAvailable: Earliest bookable departure per experience ID, for `.soonestAvailable`.
    public static func sort(
        _ experiences: [Experience],
        by sort: ExperienceSort,
        baseCity: BaseCity,
        now: Date,
        relevantDays: [Date]? = nil,
        nextAvailable: [String: Date] = [:]
    ) -> [Experience] {
        let days = relevantDays ?? [TaipeiTime.calendar.startOfDay(for: now)]

        return experiences
            .enumerated()
            .map { index, experience in
                Entry(
                    index: index,
                    experience: experience,
                    inSeason: seasonStatus(for: experience, relevantDays: days).isInSeason,
                    key: key(for: experience, sort: sort, baseCity: baseCity, nextAvailable: nextAvailable)
                )
            }
            .sorted(by: Entry.precedes)
            .map(\.experience)
    }

    /// In season when any relevant day falls in one of its months.
    public static func seasonStatus(for experience: Experience, relevantDays: [Date]) -> SeasonStatus {
        let calendar = TaipeiTime.calendar
        if relevantDays.contains(where: { experience.isInSeason(month: calendar.component(.month, from: $0)) }) {
            return .inSeason
        }
        let opens = relevantDays.first.flatMap { experience.nextOpenMonth(after: $0) }
        return .outOfSeason(opensInMonth: opens)
    }

    // MARK: Private

    private struct Entry {
        let index: Int
        let experience: Experience
        let inSeason: Bool
        /// Smaller first; nil goes last.
        let key: Double?

        static func precedes(_ lhs: Entry, _ rhs: Entry) -> Bool {
            if lhs.inSeason != rhs.inSeason { return lhs.inSeason }
            switch (lhs.key, rhs.key) {
            case let (left?, right?) where left != right: return left < right
            case (.some, .none): return true
            case (.none, .some): return false
            default: return lhs.index < rhs.index
            }
        }
    }

    private static func key(
        for experience: Experience,
        sort: ExperienceSort,
        baseCity: BaseCity,
        nextAvailable: [String: Date]
    ) -> Double? {
        switch sort {
        case .recommended:
            return 0
        case .priceLowToHigh:
            return Double(experience.priceFrom)
        case .nearestFirst:
            // Same fallback as the travel time shown on the card.
            return experience.travel(from: baseCity).map { Double($0.minutes) }
        case .soonestAvailable:
            // Without availability data every key is nil, so data order is kept.
            return nextAvailable[experience.id]?.timeIntervalSince1970
        }
    }
}
