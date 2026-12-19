import XCTest
@testable import AppStrings
import CoreModels

final class AppStringsTests: XCTestCase {
    func testEveryKeyHasAllFourLanguages() {
        for key in L10n.Key.allCases {
            for language in AppLanguage.allCases {
                let value = L10n.table[key]?[language] ?? ""
                XCTAssertFalse(value.isEmpty, "Missing \(language.rawValue) text for \(key.rawValue)")
            }
        }
    }

    func testTravelTextReordersPerLanguage() {
        XCTAssertEqual(L10n.travel(from: .taipei, minutes: 90, .en), "1h 30m from Taipei")
        XCTAssertEqual(L10n.travel(from: .taipei, minutes: 90, .zh), "從台北出發約 1 小時 30 分")
    }

    func testSeasonText() {
        XCTAssertEqual(L10n.season(Set(1...12), .en), "All year")
        XCTAssertEqual(L10n.season([5, 6, 7, 8, 9, 10], .en), "May – Oct")
        XCTAssertEqual(L10n.season([11, 12, 1, 2], .en), "Nov – Feb")
    }
}
