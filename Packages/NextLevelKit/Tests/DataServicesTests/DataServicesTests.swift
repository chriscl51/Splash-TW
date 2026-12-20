import XCTest
@testable import DataServices
import CoreModels

final class DataServicesTests: XCTestCase {
    func testSampleExperiencesAreCompleteInAllLanguages() {
        let all = SampleExperiences.all
        XCTAssertEqual(Set(all.map(\.id)).count, all.count, "Experience ids must be unique")
        for experience in all {
            let texts = [experience.title, experience.tagline, experience.summary,
                         experience.place, experience.regionHint, experience.meetingPoint]
                + experience.included + experience.bring + experience.goodFor
                + experience.itinerary.map(\.text)
            for text in texts {
                XCTAssertTrue(text.isComplete, "\(experience.id) has a missing translation: \(text.en)")
            }
            XCTAssertFalse(experience.travelMinutes.isEmpty, "\(experience.id) needs a travel time")
            XCTAssertFalse(experience.startTimes.isEmpty, "\(experience.id) needs a start time")
        }
    }

    func testAvailabilityIsStableAndInSeason() {
        guard let experience = SampleExperiences.all.first else { return XCTFail("No sample data") }
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let first = MockAvailabilityService.makeSlots(for: experience, from: start, days: 21)
        let second = MockAvailabilityService.makeSlots(for: experience, from: start, days: 21)
        XCTAssertEqual(first, second)
        for slot in first {
            let month = TaipeiTime.calendar.component(.month, from: slot.day)
            XCTAssertTrue(experience.isInSeason(month: month))
            XCTAssertLessThanOrEqual(slot.remaining, slot.capacity)
        }
    }

    private func taipeiDay(_ year: Int, _ month: Int, _ day: Int) -> Date {
        TaipeiTime.calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func experience(_ id: String) -> Experience {
        SampleExperiences.all.first { $0.id == id }!
    }

    func testSampleReviewsAreInSeasonAndMarked() {
        let calendar = TaipeiTime.calendar
        for experience in SampleExperiences.all {
            XCTAssertFalse(experience.reviews.isEmpty, "\(experience.id) needs reviews")
            for review in experience.reviews {
                XCTAssertEqual(review.experienceID, experience.id)
                XCTAssertTrue(review.isSampleData && review.isVerifiedBooking)
                XCTAssertEqual(calendar.component(.year, from: review.tripDate), 2026)
                XCTAssertTrue(experience.isInSeason(month: calendar.component(.month, from: review.tripDate)),
                              "\(review.id) is outside the season")
            }
        }
        let shown = SampleExperiences.all.filter(\.reviewSummary.showsRatingOnCard)
        XCTAssertEqual(shown.count, 8)
        XCTAssertTrue(shown.allSatisfy { (6...12).contains($0.reviews.count) })
        XCTAssertTrue(SampleExperiences.all.filter { !$0.reviewSummary.showsRatingOnCard }
            .allSatisfy { (2...4).contains($0.reviews.count) })
    }

    func testStayTipsAreCompleteAndOnlyWhereSupplied() {
        let withTips: Set<String> = [
            "sunmoonlake-sup", "qingshui-kayak", "xiaoliuqiu-turtles", "kenting-reef",
            "guishan-whales", "xiuguluan-rafting", "guanziling-mud"
        ]
        for experience in SampleExperiences.all {
            if let tip = experience.stayTip {
                XCTAssertTrue(withTips.contains(experience.id))
                XCTAssertTrue(tip.areaName.isComplete && tip.reason.isComplete)
            } else {
                XCTAssertFalse(withTips.contains(experience.id), "\(experience.id) is missing its stay tip")
            }
        }
    }

    func testStayAdviceOnlyWhenTheDayIsHardToReach() {
        XCTAssertTrue(StayAdvice.shouldSuggest(for: experience("sunmoonlake-sup"), from: .taichung))
        XCTAssertTrue(StayAdvice.shouldSuggest(for: experience("kenting-reef"), from: .taichung))
        // 09:00 boat, 90 min from Taipei: leave at 07:30.
        XCTAssertFalse(StayAdvice.shouldSuggest(for: experience("guishan-whales"), from: .taipei))
        // 08:00 start, 90 min from Hualien: leave at 06:30 exactly.
        XCTAssertFalse(StayAdvice.shouldSuggest(for: experience("xiuguluan-rafting"), from: .hualien))
        XCTAssertFalse(StayAdvice.shouldSuggest(for: experience("bitan-sup"), from: .taipei))
    }

    func testSampleOffersApplyOnTheRightDays() {
        let jiaoxi = experience("jiaoxi-hotspring")
        XCTAssertEqual(jiaoxi.offer(on: taipeiDay(2026, 12, 7))?.percentOff, 15) // Monday
        XCTAssertNil(jiaoxi.offer(on: taipeiDay(2026, 12, 11)))                   // Friday
        XCTAssertNil(jiaoxi.offer(on: taipeiDay(2027, 3, 1)))                     // after the range
        XCTAssertEqual(jiaoxi.offer(on: taipeiDay(2026, 12, 7))?.discountedPrice(900), 765)

        let bitan = experience("bitan-sup")
        XCTAssertEqual(bitan.offer(on: taipeiDay(2027, 3, 2))?.maxSeatsPerSlot, 4) // Tuesday
        XCTAssertNotNil(bitan.offer(on: taipeiDay(2027, 11, 3)))                    // Wednesday
        XCTAssertNil(bitan.offer(on: taipeiDay(2027, 4, 6)))                        // Tuesday, wrong month
        XCTAssertTrue(SampleExperiences.all.flatMap(\.offers).allSatisfy(\.isSampleData))
    }

    func testRewardsAreOffByDefault() {
        let config = SampleRewards.config
        XCTAssertFalse(config.isEnabled)
        XCTAssertEqual(config.distinctWaterTypesRequired, 3)
        XCTAssertEqual(config.percentOff, 10)
        XCTAssertFalse(config.isRewardEarned(stampedWaterTypes: [.sea, .river, .lake]))
    }

    func testInMemoryPersistenceRoundTrip() async throws {
        let store = InMemoryBookingPersistence()
        let text = LocalizedText(en: "a", zh: "a", ja: "a", ko: "a")
        let booking = Booking(
            experienceID: "x", title: text, heroImage: "h", day: Date(), startTime: "09:00",
            guests: 2, totalPrice: 2000, meetingPoint: text, bring: [],
            ticketCode: "NLX-ABCDEF", paymentReference: "DEMO", isDemo: true
        )
        try await store.save([booking])
        let loaded = try await store.load()
        XCTAssertEqual(loaded, [booking])
    }

    // MARK: SwiftData persistence

    private func sampleBooking(_ code: String, status: BookingStatus = .confirmed) -> Booking {
        let text = LocalizedText(en: "a", zh: "a", ja: "a", ko: "a")
        return Booking(
            experienceID: "x", title: text, heroImage: "h", day: Date(timeIntervalSince1970: 1_800_000_000),
            startTime: "09:00", guests: 2, totalPrice: 2000, meetingPoint: text, bring: [],
            status: status, ticketCode: code, paymentReference: "DEMO", isDemo: true
        )
    }

    func testSwiftDataPersistenceKeepsOrderAndUpdates() async throws {
        let store = SwiftDataBookingPersistence(inMemory: true)
        let first = sampleBooking("NLX-AAAAAA")
        let second = sampleBooking("NLX-BBBBBB")
        try await store.save([first, second])
        let loaded = try await store.load()
        XCTAssertEqual(loaded, [first, second])

        // Cancelling one and removing the other is what gets saved next time.
        var cancelled = first
        cancelled.status = .cancelled
        try await store.save([cancelled])
        let reloaded = try await store.load()
        XCTAssertEqual(reloaded, [cancelled])
    }

    func testSwiftDataImportsJSONBookingsOnce() async throws {
        let old = sampleBooking("NLX-OLDOLD")
        let legacy = InMemoryBookingPersistence(bookings: [old])
        let store = SwiftDataBookingPersistence(inMemory: true, legacy: legacy)
        let imported = try await store.load()
        XCTAssertEqual(imported, [old])

        // After the import, SwiftData is the source: clearing it stays cleared.
        try await store.save([])
        let afterClear = try await store.load()
        XCTAssertEqual(afterClear, [])
    }

    // MARK: Same-day hot springs

    func testHotSpringsOfferTodayButNotDeparturesStartingWithinTheHour() {
        // 09:30 in Taipei: today's 10:00 is too soon, 14:00 and 18:00 are still offered.
        let now = TaipeiTime.calendar.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 9, minute: 30))!
        let today = TaipeiTime.calendar.startOfDay(for: now)
        let jiaoxi = experience("jiaoxi-hotspring")
        XCTAssertEqual(jiaoxi.waterType, .hotSpring)
        let todays = MockAvailabilityService.makeSlots(for: jiaoxi, from: now, days: 3).filter { $0.day == today }
        XCTAssertEqual(todays.map(\.startTime), ["14:00", "18:00"])
    }

    func testOtherExperiencesStillStartTomorrow() {
        let now = TaipeiTime.calendar.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 6))!
        let today = TaipeiTime.calendar.startOfDay(for: now)
        let others = SampleExperiences.all.filter { $0.waterType != .hotSpring }
        XCTAssertFalse(others.isEmpty)
        for experience in others {
            let slots = MockAvailabilityService.makeSlots(for: experience, from: now, days: 3)
            XCTAssertFalse(slots.contains { $0.day <= today }, experience.id)
        }
    }
}
