import XCTest
@testable import CoreModels

final class SeasonalIconTests: XCTestCase {
    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        TaipeiTime.calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func testChristmasWindowIsDec1ToJan6() {
        XCTAssertNil(SeasonalIcon.active(on: date(2026, 11, 30)))
        XCTAssertEqual(SeasonalIcon.active(on: date(2026, 12, 1)), .christmas)
        XCTAssertEqual(SeasonalIcon.active(on: date(2027, 1, 6)), .christmas)
        XCTAssertNil(SeasonalIcon.active(on: date(2027, 1, 7)))
    }

    func testSeasonKeySpansNewYear() {
        XCTAssertEqual(SeasonalIcon.christmas.seasonKey(for: date(2026, 12, 20)), "christmas-2026")
        XCTAssertEqual(SeasonalIcon.christmas.seasonKey(for: date(2027, 1, 3)), "christmas-2026")
    }

    func testRecognisesSeasonalIconNames() {
        XCTAssertTrue(SeasonalIcon.isSeasonalIconName("AppIcon-Christmas"))
        XCTAssertFalse(SeasonalIcon.isSeasonalIconName(nil))
        XCTAssertFalse(SeasonalIcon.isSeasonalIconName("AppIcon"))
    }
}
