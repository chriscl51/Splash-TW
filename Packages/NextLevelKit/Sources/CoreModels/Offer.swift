import Foundation

/// A limited discount on selected weekdays within a range of Taipei days.
public struct Offer: Hashable, Codable, Sendable {
    public let percentOff: Int
    /// Calendar weekdays: 1 = Sunday, 2 = Monday ... 7 = Saturday.
    public let weekdays: Set<Int>
    /// First and last Taipei day the offer applies (both inclusive).
    public let firstDay: Date
    public let lastDay: Date
    /// Discounted seats available on each departure.
    public let maxSeatsPerSlot: Int
    public let isSampleData: Bool

    public init(
        percentOff: Int,
        weekdays: Set<Int>,
        firstDay: Date,
        lastDay: Date,
        maxSeatsPerSlot: Int,
        isSampleData: Bool = true
    ) {
        self.percentOff = min(max(percentOff, 0), 100)
        self.weekdays = weekdays
        self.firstDay = firstDay
        self.lastDay = lastDay
        self.maxSeatsPerSlot = max(maxSeatsPerSlot, 0)
        self.isSampleData = isSampleData
    }

    /// True when the departure day falls inside the range on one of the offer's weekdays.
    public func applies(on day: Date) -> Bool {
        let calendar = TaipeiTime.calendar
        let day = calendar.startOfDay(for: day)
        guard day >= calendar.startOfDay(for: firstDay),
              day <= calendar.startOfDay(for: lastDay) else { return false }
        return weekdays.contains(calendar.component(.weekday, from: day))
    }

    /// Price per person after the discount, rounded to the nearest TWD.
    public func discountedPrice(_ price: Int) -> Int {
        Int((Double(price) * Double(100 - percentOff) / 100).rounded())
    }
}

extension Experience {
    /// The best offer for a departure day, if any.
    public func offer(on day: Date) -> Offer? {
        offers
            .filter { $0.applies(on: day) }
            .max { $0.percentOff < $1.percentOff }
    }
}
