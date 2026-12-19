import Foundation

/// Holiday app icons. Each case maps to an alternate icon set in the app's
/// Assets catalog and a date window (Asia/Taipei).
public enum SeasonalIcon: String, CaseIterable, Sendable {
    /// Splash snowman: December 1 through January 6.
    case christmas

    /// Name of the alternate icon set in Assets.xcassets (must also be listed in
    /// the target's "Alternate App Icon Sets" build setting).
    public var iconName: String {
        switch self {
        case .christmas: return "AppIcon-Christmas"
        }
    }

    public func isActive(on date: Date, calendar: Calendar = TaipeiTime.calendar) -> Bool {
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        switch self {
        case .christmas:
            return month == 12 || (month == 1 && day <= 6)
        }
    }

    /// Identifies one season, e.g. "christmas-2026" for Dec 2026 – Jan 6 2027,
    /// so the visitor is asked at most once per season.
    public func seasonKey(for date: Date, calendar: Calendar = TaipeiTime.calendar) -> String {
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        switch self {
        case .christmas:
            return "\(rawValue)-\(month == 1 ? year - 1 : year)"
        }
    }

    /// The seasonal icon for this date, if any.
    public static func active(on date: Date, calendar: Calendar = TaipeiTime.calendar) -> SeasonalIcon? {
        allCases.first { $0.isActive(on: date, calendar: calendar) }
    }

    /// True if `iconName` belongs to one of the seasonal icons.
    public static func isSeasonalIconName(_ iconName: String?) -> Bool {
        guard let iconName else { return false }
        return allCases.contains { $0.iconName == iconName }
    }
}
