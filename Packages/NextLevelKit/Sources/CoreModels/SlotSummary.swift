import Foundation

/// What is known about an experience's next bookable departure.
public enum NextSlotStatus: Hashable, Sendable {
    /// Still loading, or loading failed: show nothing and hide nothing.
    case unknown
    case available(Slot)
    /// Loaded, and no departure fits the party size, days and times.
    case none

    public var slot: Slot? {
        if case .available(let slot) = self { return slot }
        return nil
    }
}

/// The availability line on a feed card, as a plain value.
public enum CardSlotLine: Hashable, Sendable {
    case hidden
    /// "Next: Tomorrow 08:30 · 3 left"; `isLow` highlights the seat count.
    case next(Slot, isLow: Bool)
    /// "Fully booked for your dates"
    case fullyBooked
}

public enum SlotSummary {
    /// At or below this many seats, a departure counts as nearly full.
    public static let lowAvailabilityThreshold = 3

    /// Earliest departure with at least `partySize` seats left (1 when not set),
    /// optionally limited to `days` (start of day, Asia/Taipei) and `timesOfDay`
    /// (empty means any time).
    public static func nextAvailable(
        in slots: [Slot],
        partySize: Int?,
        days: [Date]?,
        timesOfDay: Set<TimeOfDay>
    ) -> Slot? {
        let seatsNeeded = max(partySize ?? 1, 1)
        let calendar = TaipeiTime.calendar
        let allowedDays = days.map { Set($0.map { calendar.startOfDay(for: $0) }) }

        return slots
            .filter { $0.remaining >= seatsNeeded }
            .filter { allowedDays?.contains(calendar.startOfDay(for: $0.day)) ?? true }
            .filter { slot in
                timesOfDay.isEmpty || TimeOfDay.from(startTime: slot.startTime).map(timesOfDay.contains) == true
            }
            .min { $0.startDate < $1.startDate }
    }

    public static func isLowAvailability(_ slot: Slot) -> Bool {
        slot.remaining <= lowAvailabilityThreshold
    }

    /// Out-of-season cards already say when they open, so they get no slot line.
    public static func cardLine(status: NextSlotStatus, season: SeasonStatus) -> CardSlotLine {
        guard season.isInSeason else { return .hidden }
        switch status {
        case .unknown: return .hidden
        case .available(let slot): return .next(slot, isLow: isLowAvailability(slot))
        case .none: return .fullyBooked
        }
    }
}
