import Foundation
@testable import CoreModels

/// Hand-made experiences and fixed dates for the filter and sort tests.
/// Independent of SampleExperiences so data edits never break logic tests.
enum Fixture {
    /// Monday 2026-12-07, 10:00 in Asia/Taipei.
    static let now = date(2026, 12, 7, hour: 10)

    /// A moment on the given Taipei day.
    static func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        return TaipeiTime.calendar.date(from: components)!
    }

    /// Start of the given Taipei day.
    static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        date(year, month, day)
    }

    static func experience(
        id: String,
        vibe: Vibe = .chill,
        length: TripLength = .halfDay,
        water: WaterType = .sea,
        swim: SwimLevel = .none,
        travel: [BaseCity: Int] = [.taipei: 60],
        months: Set<Int> = Set(1...12),
        price: Int = 1000,
        minAge: Int = 0,
        startTimes: [String] = ["09:00"]
    ) -> Experience {
        let text = LocalizedText(en: id, zh: id, ja: id, ko: id)
        return Experience(
            id: id, title: text, tagline: text, summary: text,
            heroImage: "h", galleryImages: [],
            vibe: vibe, length: length, waterType: water, swimLevel: swim,
            travelMinutes: travel, bestMonths: months, durationHours: 3,
            priceFrom: price, minAge: minAge, startTimes: startTimes,
            itinerary: [], included: [], bring: [], goodFor: [],
            place: text, regionHint: text, meetingPoint: text
        )
    }
}
