import Foundation

/// Choices made while browsing that the booking screen should start with.
/// Every field is optional; booking falls back to its usual defaults.
public struct BookingPrefill: Hashable, Sendable {
    public let day: Date?
    public let startTime: String?
    public let guests: Int?

    public static let empty = BookingPrefill(day: nil, startTime: nil, guests: nil)

    public init(day: Date?, startTime: String?, guests: Int?) {
        self.day = day
        self.startTime = startTime
        self.guests = guests
    }

    /// Day and time from the departure that matched the filter, guests from the party size.
    public static func make(from filter: ExperienceFilter, nextSlot: Slot?) -> BookingPrefill {
        BookingPrefill(day: nextSlot?.day, startTime: nextSlot?.startTime, guests: filter.partySize)
    }

    public var isEmpty: Bool {
        self == .empty
    }

    /// The prefilled departure, if it is still offered with enough seats for the group.
    public func matchingSlot(in slots: [Slot]) -> Slot? {
        guard let day, let startTime else { return nil }
        let calendar = TaipeiTime.calendar
        let seatsNeeded = max(guests ?? 1, 1)
        return slots.first { slot in
            calendar.isDate(slot.day, inSameDayAs: day)
                && slot.startTime == startTime
                && slot.remaining >= seatsNeeded
        }
    }
}
