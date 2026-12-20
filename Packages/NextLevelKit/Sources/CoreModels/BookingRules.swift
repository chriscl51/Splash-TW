import Foundation

/// Booking policy shared by date filters, date pickers and saved-filter cleanup.
public enum BookingRules {
    /// Same-day booking is not offered (except hot springs, see `minimumDaysAhead(for:)`):
    /// the earliest bookable day is today + this many days.
    public static let minimumDaysAhead = 1

    /// How far ahead the date picker reaches.
    public static let maximumDaysAhead = 90

    /// A same-day departure must start at least this long after booking.
    public static let sameDayLeadTime: TimeInterval = 60 * 60

    /// Hot springs are the exception: no capacity planning on the water, so they
    /// can be booked for today. Everything else starts tomorrow.
    public static func minimumDaysAhead(for experience: Experience) -> Int {
        experience.waterType == .hotSpring ? 0 : minimumDaysAhead
    }

    /// False for a departure that starts within `sameDayLeadTime` of `now` (or already started).
    public static func isStillBookable(_ slot: Slot, now: Date) -> Bool {
        slot.startDate >= now.addingTimeInterval(sameDayLeadTime)
    }

    /// Start of the earliest bookable day in Asia/Taipei.
    public static func earliestBookableDay(now: Date, minimumDaysAhead: Int = minimumDaysAhead) -> Date {
        day(offset: minimumDaysAhead, from: now)
    }

    /// Start of the last day the date picker offers in Asia/Taipei.
    public static func latestBookableDay(now: Date) -> Date {
        day(offset: maximumDaysAhead, from: now)
    }

    private static func day(offset: Int, from now: Date) -> Date {
        let calendar = TaipeiTime.calendar
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }
}
