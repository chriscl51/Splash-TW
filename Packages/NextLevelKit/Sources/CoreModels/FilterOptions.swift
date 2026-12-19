import Foundation

// Option types for `ExperienceFilter`. Feelings, time, budget and people only;
// never regions.

// MARK: - Date

/// When the visitor wants to go. Days are always resolved in Asia/Taipei and never
/// earlier than `BookingRules.earliestBookableDay`.
public enum DateChoice: Hashable, Codable, Sendable {
    case tomorrow
    case thisWeekend
    case on(Date)

    /// The preset choices offered in menus (a specific date is picked separately).
    public static let presets: [DateChoice] = [.tomorrow, .thisWeekend]

    /// Start-of-day dates this choice covers. Days before the earliest bookable day
    /// are dropped, so the result can be empty (e.g. "This weekend" on a Sunday).
    public func resolvedDays(now: Date, minimumDaysAhead: Int = BookingRules.minimumDaysAhead) -> [Date] {
        let calendar = TaipeiTime.calendar
        let today = calendar.startOfDay(for: now)
        let earliest = BookingRules.earliestBookableDay(now: now, minimumDaysAhead: minimumDaysAhead)

        let candidates: [Date]
        switch self {
        case .tomorrow:
            candidates = [calendar.date(byAdding: .day, value: 1, to: today)].compactMap { $0 }
        case .thisWeekend:
            candidates = Self.weekend(from: today, calendar: calendar)
        case .on(let date):
            candidates = [calendar.startOfDay(for: date)]
        }
        return candidates.filter { $0 >= earliest }
    }

    /// False when the choice currently covers no bookable day.
    public func isOffered(now: Date, minimumDaysAhead: Int = BookingRules.minimumDaysAhead) -> Bool {
        !resolvedDays(now: now, minimumDaysAhead: minimumDaysAhead).isEmpty
    }

    /// Presets to show in menus: those that resolve to at least one bookable day.
    public static func availableOptions(now: Date, minimumDaysAhead: Int = BookingRules.minimumDaysAhead) -> [DateChoice] {
        presets.filter { $0.isOffered(now: now, minimumDaysAhead: minimumDaysAhead) }
    }

    /// Range for the "Pick a date" calendar: earliest bookable day to 90 days ahead.
    public static func pickableRange(now: Date) -> ClosedRange<Date> {
        BookingRules.earliestBookableDay(now: now)...BookingRules.latestBookableDay(now: now)
    }

    /// The day the calendar shows: the picked date when it is still in range,
    /// otherwise the earliest bookable day.
    public static func calendarDay(for choice: DateChoice?, now: Date) -> Date {
        let range = pickableRange(now: now)
        if case .on(let date)? = choice {
            let day = TaipeiTime.calendar.startOfDay(for: date)
            if range.contains(day) { return day }
        }
        return range.lowerBound
    }

    /// Coming Saturday + Sunday; on Saturday both days, on Sunday only Sunday.
    private static func weekend(from today: Date, calendar: Calendar) -> [Date] {
        // Gregorian weekday: 1 = Sunday … 7 = Saturday.
        let weekday = calendar.component(.weekday, from: today)
        let daysToSaturday = weekday == 1 ? -1 : 7 - weekday
        let saturday = calendar.date(byAdding: .day, value: daysToSaturday, to: today) ?? today
        let sunday = calendar.date(byAdding: .day, value: 1, to: saturday) ?? saturday
        return [saturday, sunday].filter { $0 >= today }
    }
}

// MARK: - Budget

public enum BudgetLimit: String, CaseIterable, Identifiable, Codable, Sendable {
    case upTo1000
    case upTo1500

    public var id: String { rawValue }

    /// Highest `priceFrom` (TWD per person) that passes.
    public var maxPrice: Int {
        switch self {
        case .upTo1000: return 1000
        case .upTo1500: return 1500
        }
    }
}

// MARK: - People

/// Age of the youngest guest in the group.
public enum GuestAgeGroup: String, CaseIterable, Identifiable, Codable, Sendable {
    case adultsOnly
    case under12
    case under6
    case under3

    public var id: String { rawValue }

    public var youngestAge: Int {
        switch self {
        case .adultsOnly: return 18
        case .under12: return 11
        case .under6: return 5
        case .under3: return 2
        }
    }

    /// The experience is fine for the group if its minimum age is not above the youngest guest.
    public func allows(minAge: Int) -> Bool {
        minAge <= youngestAge
    }
}

// MARK: - Time of day

public enum TimeOfDay: String, CaseIterable, Identifiable, Codable, Sendable {
    /// Before 07:00
    case earlyMorning
    /// 07:00–11:59
    case morning
    /// 12:00–16:59
    case afternoon
    /// 17:00 and later
    case evening

    public var id: String { rawValue }

    /// Parses an "HH:mm" start time. Returns nil for anything that isn't a valid time.
    public static func from(startTime: String) -> TimeOfDay? {
        let parts = startTime.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let hour = Int(parts[0]), let minute = Int(parts[1]),
              (0...23).contains(hour), (0...59).contains(minute) else {
            return nil
        }
        switch hour * 60 + minute {
        case ..<(7 * 60): return .earlyMorning
        case ..<(12 * 60): return .morning
        case ..<(17 * 60): return .afternoon
        default: return .evening
        }
    }
}

// MARK: - Travel

public enum TravelLimit: String, CaseIterable, Identifiable, Codable, Sendable {
    case oneHour
    case twoHours
    case threeHours

    public var id: String { rawValue }

    public var minutes: Int {
        switch self {
        case .oneHour: return 60
        case .twoHours: return 120
        case .threeHours: return 180
        }
    }
}

// MARK: - Swimming

/// How well the visitor swims. `.confident` means no restriction.
public enum SwimAbility: String, CaseIterable, Identifiable, Codable, Sendable {
    case cannotSwim
    case basic
    case confident

    public var id: String { rawValue }

    public func allows(_ level: SwimLevel) -> Bool {
        switch self {
        case .cannotSwim: return level == .none
        case .basic: return level != .confident
        case .confident: return true
        }
    }
}

// MARK: - Sort

public enum ExperienceSort: String, CaseIterable, Identifiable, Codable, Sendable {
    case recommended
    case priceLowToHigh
    case nearestFirst
    case soonestAvailable

    public var id: String { rawValue }
}
