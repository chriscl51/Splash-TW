import Foundation

public extension Experience {
    /// Parts of the day this experience departs in, from its start times.
    var timesOfDay: Set<TimeOfDay> {
        Set(startTimes.compactMap(TimeOfDay.from(startTime:)))
    }

    /// True if it runs on at least one of `days` (month in season and it has departures).
    func isAvailable(onAnyOf days: [Date]) -> Bool {
        guard !startTimes.isEmpty else { return false }
        let calendar = TaipeiTime.calendar
        return days.contains { isInSeason(month: calendar.component(.month, from: $0)) }
    }

    /// The next season month after the month of `date`, wrapping into next year.
    /// Nil when the experience has no season months.
    func nextOpenMonth(after date: Date) -> Int? {
        let month = TaipeiTime.calendar.component(.month, from: date)
        return (1...12)
            .map { (month - 1 + $0) % 12 + 1 }
            .first { bestMonths.contains($0) }
    }
}
