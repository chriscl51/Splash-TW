import Foundation
import Testing
@testable import CoreModels

@Suite("ExperienceSorter and ExperienceSearch")
struct ExperienceSorterTests {
    private func sorted(
        _ items: [Experience],
        by sort: ExperienceSort,
        relevantDays: [Date]? = nil,
        nextAvailable: [String: Date] = [:]
    ) -> [String] {
        ExperienceSorter.sort(
            items, by: sort, baseCity: .taipei, now: Fixture.now,
            relevantDays: relevantDays, nextAvailable: nextAvailable
        ).map(\.id)
    }

    // MARK: Season grouping

    @Test func inSeasonFirstThenOutOfSeasonInDataOrder() {
        let items = [
            Fixture.experience(id: "summerA", months: Set(4...10)),
            Fixture.experience(id: "december", months: [12]),
            Fixture.experience(id: "allYear"),
            Fixture.experience(id: "summerB", months: Set(5...9))
        ]
        #expect(sorted(items, by: .recommended) == ["december", "allYear", "summerA", "summerB"])
    }

    @Test func noSeasonMonthsGoLast() {
        let items = [Fixture.experience(id: "never", months: []), Fixture.experience(id: "now", months: [12])]
        #expect(sorted(items, by: .recommended) == ["now", "never"])
    }

    @Test func relevantDaysDecideTheSeason() {
        let items = [Fixture.experience(id: "december", months: [12]), Fixture.experience(id: "january", months: [1])]
        #expect(sorted(items, by: .recommended) == ["december", "january"])
        #expect(sorted(items, by: .recommended, relevantDays: [Fixture.day(2027, 1, 5)]) == ["january", "december"])
    }

    // MARK: Sort modes

    @Test func priceLowToHighInsideEachGroup() {
        let items = [
            Fixture.experience(id: "in-1500", price: 1500),
            Fixture.experience(id: "out-500", months: [6], price: 500),
            Fixture.experience(id: "in-800", price: 800),
            Fixture.experience(id: "out-400", months: [6], price: 400)
        ]
        #expect(sorted(items, by: .priceLowToHigh) == ["in-800", "in-1500", "out-400", "out-500"])
    }

    @Test func priceTiesKeepDataOrder() {
        let items = ["c", "a", "b"].map { Fixture.experience(id: $0, price: 1000) }
        #expect(sorted(items, by: .priceLowToHigh) == ["c", "a", "b"])
    }

    @Test func nearestFirstUsesClosestCityFallbackAndPutsNoTravelLast() {
        let items = [
            Fixture.experience(id: "none", travel: [:]),
            Fixture.experience(id: "taipei90", travel: [.taipei: 90]),
            Fixture.experience(id: "fallback30", travel: [.kaohsiung: 30, .taichung: 200]),
            Fixture.experience(id: "taipei60", travel: [.taipei: 60])
        ]
        #expect(sorted(items, by: .nearestFirst) == ["fallback30", "taipei60", "taipei90", "none"])
    }

    @Test func soonestAvailableWithoutDataKeepsDataOrder() {
        let items = ["b", "a", "c"].map { Fixture.experience(id: $0) }
        #expect(sorted(items, by: .soonestAvailable) == ["b", "a", "c"])
    }

    @Test func soonestAvailableUsesNextAvailableAndMissingGoesLast() {
        let items = ["b", "a", "c", "d"].map { Fixture.experience(id: $0) }
        let next = [
            "a": Fixture.date(2026, 12, 9, hour: 8),
            "c": Fixture.date(2026, 12, 8, hour: 14),
            "d": Fixture.date(2026, 12, 8, hour: 9)
        ]
        #expect(sorted(items, by: .soonestAvailable, nextAvailable: next) == ["d", "c", "a", "b"])
    }

    // MARK: Season status

    @Test func seasonStatus() {
        let days = [Fixture.day(2026, 12, 8)]
        #expect(ExperienceSorter.seasonStatus(for: Fixture.experience(id: "d", months: [12]), relevantDays: days) == .inSeason)
        #expect(ExperienceSorter.seasonStatus(for: Fixture.experience(id: "s", months: Set(4...10)), relevantDays: days) == .outOfSeason(opensInMonth: 4))
        #expect(ExperienceSorter.seasonStatus(for: Fixture.experience(id: "e", months: []), relevantDays: days) == .outOfSeason(opensInMonth: nil))
        #expect(ExperienceSorter.seasonStatus(for: Fixture.experience(id: "d", months: [12]), relevantDays: []) == .outOfSeason(opensInMonth: nil))
    }

    // MARK: ExperienceSearch

    @Test func searchWithoutDateKeepsOutOfSeasonLastWithChip() {
        let items = [
            Fixture.experience(id: "summer", months: Set(4...10), price: 500),
            Fixture.experience(id: "december", months: [12], price: 2000)
        ]
        let filter = ExperienceFilter(sort: .priceLowToHigh)
        let results = ExperienceSearch.results(experiences: items, filter: filter, baseCity: .taipei, now: Fixture.now)
        #expect(results.map(\.id) == ["december", "summer"])
        #expect(ExperienceSearch.seasonStatus(for: items[0], filter: filter, now: Fixture.now) == .outOfSeason(opensInMonth: 4))
    }

    @Test func searchHidesSoldOutOnlyWhileADateIsChosen() {
        let items = ["a", "b", "c"].map { Fixture.experience(id: $0) }
        let soldOut: Set<String> = ["b"]
        let withDate = ExperienceFilter(date: .tomorrow)
        #expect(ExperienceSearch.results(experiences: items, filter: withDate, baseCity: .taipei, now: Fixture.now, unavailableIDs: soldOut).map(\.id) == ["a", "c"])
        #expect(ExperienceSearch.count(experiences: items, filter: withDate, baseCity: .taipei, now: Fixture.now, unavailableIDs: soldOut) == 2)
        #expect(ExperienceSearch.results(experiences: items, filter: ExperienceFilter(), baseCity: .taipei, now: Fixture.now, unavailableIDs: soldOut).map(\.id) == ["a", "b", "c"])
    }

    @Test func suggestionCountsSoldOutHiding() {
        let items = ["a", "b"].map { Fixture.experience(id: $0) }
        let filter = ExperienceFilter(date: .tomorrow, partySize: 2)
        let suggestion = ExperienceSearch.suggestion(experiences: items, filter: filter, baseCity: .taipei, now: Fixture.now, unavailableIDs: ["a", "b"])
        #expect(suggestion == FilterRelaxation.Suggestion(criterion: .date, resultCount: 2))
    }

    @Test func searchSortsSoonestAvailable() {
        let items = ["a", "b", "c"].map { Fixture.experience(id: $0) }
        let next = ["c": Fixture.date(2026, 12, 8, hour: 8), "a": Fixture.date(2026, 12, 8, hour: 13)]
        let results = ExperienceSearch.results(
            experiences: items, filter: ExperienceFilter(sort: .soonestAvailable),
            baseCity: .taipei, now: Fixture.now, nextAvailable: next
        )
        #expect(results.map(\.id) == ["c", "a", "b"])
    }

    @Test func searchWithDateFiltersOutOfSeasonAndAgreesWithStatus() {
        let items = [Fixture.experience(id: "december", months: [12]), Fixture.experience(id: "january", months: [1])]
        let filter = ExperienceFilter(date: .on(Fixture.day(2027, 1, 5)))
        let results = ExperienceSearch.results(experiences: items, filter: filter, baseCity: .taipei, now: Fixture.now)
        #expect(results.map(\.id) == ["january"])
        #expect(ExperienceSearch.seasonStatus(for: items[1], filter: filter, now: Fixture.now) == .inSeason)
        #expect(ExperienceSearch.count(experiences: items, filter: filter, baseCity: .taipei, now: Fixture.now) == 1)
    }
}
