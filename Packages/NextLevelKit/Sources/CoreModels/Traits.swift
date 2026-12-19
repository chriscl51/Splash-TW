import Foundation

/// Cities foreign visitors actually know. Distance is always shown from one of these,
/// never as a county name.
public enum BaseCity: String, CaseIterable, Identifiable, Codable, Sendable {
    case taipei
    case taichung
    case kaohsiung
    case hualien

    public var id: String { rawValue }
}

/// How the experience feels.
public enum Vibe: String, CaseIterable, Identifiable, Codable, Sendable {
    case chill
    case thrill

    public var id: String { rawValue }
}

/// How much of the day it takes, door to door from the base city.
public enum TripLength: String, CaseIterable, Identifiable, Codable, Sendable {
    case halfDay
    case fullDay

    public var id: String { rawValue }
}

/// What kind of water.
public enum WaterType: String, CaseIterable, Identifiable, Codable, Sendable {
    case sea
    case river
    case lake
    case hotSpring

    public var id: String { rawValue }
}

/// Swimming ability needed.
public enum SwimLevel: String, CaseIterable, Identifiable, Codable, Sendable {
    case none
    case basic
    case confident

    public var id: String { rawValue }

    public var requiresSwimming: Bool { self != .none }
}

/// Fixed Asia/Taipei calendar so dates never shift with the visitor's phone time zone.
public enum TaipeiTime {
    public static var timeZone: TimeZone {
        TimeZone(identifier: "Asia/Taipei") ?? .current
    }

    public static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    /// Combines a day with an "HH:mm" start time.
    public static func date(on day: Date, at time: String) -> Date {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        let hour = parts.first ?? 0
        let minute = parts.count > 1 ? parts[1] : 0
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}

public enum Formatting {
    /// "NT$1,600"
    public static func twd(_ amount: Int) -> String {
        "NT$" + amount.formatted(.number.locale(Locale(identifier: "en_US")))
    }
}

public enum Pricing {
    public static func total(unitPrice: Int, guests: Int) -> Int {
        unitPrice * max(guests, 1)
    }
}
