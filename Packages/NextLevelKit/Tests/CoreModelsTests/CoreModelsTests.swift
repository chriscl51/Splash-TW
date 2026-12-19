import XCTest
@testable import CoreModels

final class CoreModelsTests: XCTestCase {
    private func make(
        id: String,
        vibe: Vibe = .chill,
        length: TripLength = .halfDay,
        water: WaterType = .sea,
        swim: SwimLevel = .none,
        travel: [BaseCity: Int] = [.taipei: 60],
        price: Int = 1000
    ) -> Experience {
        let text = LocalizedText(en: id, zh: id, ja: id, ko: id)
        return Experience(
            id: id, title: text, tagline: text, summary: text,
            heroImage: "h", galleryImages: [],
            vibe: vibe, length: length, waterType: water, swimLevel: swim,
            travelMinutes: travel, bestMonths: Set(1...12), durationHours: 3,
            priceFrom: price, minAge: 0, startTimes: ["09:00"],
            itinerary: [], included: [], bring: [], goodFor: [],
            place: text, regionHint: text, meetingPoint: text
        )
    }

    func testFilterHidesSwimmingWhenVisitorCannotSwim() {
        let items = [make(id: "a", swim: .none), make(id: "b", swim: .basic)]
        let filter = ExperienceFilter(swimAbility: .cannotSwim)
        XCTAssertEqual(filter.apply(to: items, baseCity: .taipei).map(\.id), ["a"])
    }

    func testNearbyFilterUsesBaseCity() {
        let items = [
            make(id: "near", travel: [.taipei: 60]),
            make(id: "far", travel: [.taipei: 200]),
            make(id: "south", travel: [.kaohsiung: 30])
        ]
        let filter = ExperienceFilter(travelLimit: .twoHours)
        XCTAssertEqual(filter.apply(to: items, baseCity: .taipei).map(\.id), ["near"])
        XCTAssertEqual(filter.activeCount, 1)
    }

    func testTravelFallsBackToClosestCity() {
        let item = make(id: "x", travel: [.kaohsiung: 100, .taichung: 220])
        let travel = item.travel(from: .taipei)
        XCTAssertEqual(travel?.city, .kaohsiung)
        XCTAssertEqual(travel?.minutes, 100)
    }

    func testVibeMatcherPrefersWaterTypeThenFeeling() {
        let items = [
            make(id: "calm-sea", vibe: .chill, water: .sea),
            make(id: "wild-river-half", vibe: .thrill, length: .halfDay, water: .river),
            make(id: "wild-river-full", vibe: .thrill, length: .fullDay, water: .river)
        ]
        let result = VibeMatcher.recommend(from: items, traits: [.river, .adrenaline, .halfDay], limit: 2)
        XCTAssertEqual(result.map(\.id), ["wild-river-half", "wild-river-full"])
    }

    func testPricingNeverChargesForZeroGuests() {
        XCTAssertEqual(Pricing.total(unitPrice: 1500, guests: 0), 1500)
        XCTAssertEqual(Pricing.total(unitPrice: 1500, guests: 3), 4500)
    }

    func testSlotStartDateUsesTaipeiTime() {
        let day = TaipeiTime.calendar.startOfDay(for: Date(timeIntervalSince1970: 1_800_000_000))
        let slot = Slot(experienceID: "x", day: day, startTime: "08:30", capacity: 10, remaining: 3)
        let parts = TaipeiTime.calendar.dateComponents([.hour, .minute], from: slot.startDate)
        XCTAssertEqual(parts.hour, 8)
        XCTAssertEqual(parts.minute, 30)
    }

    func testTicketCodeFormat() {
        let code = Booking.makeTicketCode()
        XCTAssertTrue(code.hasPrefix("NLX-"))
        XCTAssertEqual(code.count, 10)
    }
}
