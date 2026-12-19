import Foundation
import CoreModels

// Ref: off-peak weekday deals seen on KKday/Klook listings; values are made up.
enum SampleOffers {
    private static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        TaipeiTime.calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    // Calendar weekdays: 2 = Monday ... 5 = Thursday.
    private static let mondayToThursday: Set<Int> = [2, 3, 4, 5]
    private static let tuesdayWednesday: Set<Int> = [3, 4]

    private static let winterHotSpring = Offer(
        percentOff: 15, weekdays: mondayToThursday,
        firstDay: day(2026, 12, 1), lastDay: day(2027, 2, 28), maxSeatsPerSlot: 6
    )

    static let byExperienceID: [String: [Offer]] = [
        "jiaoxi-hotspring": [winterHotSpring],
        "guanziling-mud": [winterHotSpring],
        "bitan-sup": [
            Offer(percentOff: 10, weekdays: tuesdayWednesday,
                  firstDay: day(2027, 3, 1), lastDay: day(2027, 3, 31), maxSeatsPerSlot: 4),
            Offer(percentOff: 10, weekdays: tuesdayWednesday,
                  firstDay: day(2027, 11, 1), lastDay: day(2027, 11, 30), maxSeatsPerSlot: 4)
        ]
    ]
}
