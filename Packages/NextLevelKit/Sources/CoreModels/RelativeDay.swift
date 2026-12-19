import Foundation

/// How a day relates to today in Asia/Taipei, for "Today" / "Tomorrow" / "Friday" / "Dec 20".
public enum RelativeDay: Hashable, Sendable {
    case today
    case tomorrow
    /// 2–6 days ahead: shown as the weekday name.
    case thisWeek(Date)
    /// Further ahead, or in the past: shown as a date.
    case later(Date)

    public static func of(_ day: Date, now: Date) -> RelativeDay {
        let calendar = TaipeiTime.calendar
        let offset = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: day)
        ).day ?? 0

        switch offset {
        case 0: return .today
        case 1: return .tomorrow
        case 2...6: return .thisWeek(day)
        default: return .later(day)
        }
    }
}
