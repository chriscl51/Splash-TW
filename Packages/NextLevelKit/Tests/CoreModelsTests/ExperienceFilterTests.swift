import Foundation
import Testing
@testable import CoreModels

@Suite("ExperienceFilter")
struct ExperienceFilterTests {
    private func ids(_ filter: ExperienceFilter, _ items: [Experience], baseCity: BaseCity = .taipei) -> [String] {
        filter.apply(to: items, baseCity: baseCity, now: Fixture.now).map(\.id)
    }

    // MARK: Each criterion alone

    @Test func defaultFilterShowsEverything() {
        let items = [Fixture.experience(id: "a"), Fixture.experience(id: "b", months: [4])]
        #expect(ids(ExperienceFilter(), items) == ["a", "b"])
        #expect(ExperienceFilter().activeCount == 0)
    }

    @Test func vibe() {
        let items = [Fixture.experience(id: "chill", vibe: .chill), Fixture.experience(id: "thrill", vibe: .thrill)]
        #expect(ids(ExperienceFilter(vibe: .thrill), items) == ["thrill"])
    }

    @Test func length() {
        let items = [Fixture.experience(id: "half", length: .halfDay), Fixture.experience(id: "full", length: .fullDay)]
        #expect(ids(ExperienceFilter(length: .fullDay), items) == ["full"])
    }

    @Test func waterType() {
        let items = [Fixture.experience(id: "sea", water: .sea), Fixture.experience(id: "lake", water: .lake)]
        #expect(ids(ExperienceFilter(waterType: .lake), items) == ["lake"])
    }

    @Test func swimAbility() {
        let items = [
            Fixture.experience(id: "none", swim: .none),
            Fixture.experience(id: "basic", swim: .basic),
            Fixture.experience(id: "confident", swim: .confident)
        ]
        #expect(ids(ExperienceFilter(swimAbility: .cannotSwim), items) == ["none"])
        #expect(ids(ExperienceFilter(swimAbility: .basic), items) == ["none", "basic"])
        #expect(ids(ExperienceFilter(swimAbility: .confident), items) == ["none", "basic", "confident"])
    }

    @Test func travelUsesExactBaseCity() {
        let items = [
            Fixture.experience(id: "60", travel: [.taipei: 60]),
            Fixture.experience(id: "61", travel: [.taipei: 61]),
            Fixture.experience(id: "south", travel: [.kaohsiung: 30])
        ]
        #expect(ids(ExperienceFilter(travelLimit: .oneHour), items) == ["60"])
        #expect(ids(ExperienceFilter(travelLimit: .oneHour), items, baseCity: .kaohsiung) == ["south"])
    }

    @Test func dateHidesOutOfSeason() {
        let items = [
            Fixture.experience(id: "december", months: [12]),
            Fixture.experience(id: "summer", months: Set(4...10)),
            Fixture.experience(id: "january", months: [1])
        ]
        #expect(ids(ExperienceFilter(date: .tomorrow), items) == ["december"])
        #expect(ids(ExperienceFilter(date: .on(Fixture.day(2027, 1, 5))), items) == ["january"])
    }

    @Test func dateThatResolvesToNoDaysMatchesNothing() {
        let sunday = Fixture.date(2026, 12, 13, hour: 10)
        let filter = ExperienceFilter(date: .thisWeekend)
        #expect(filter.apply(to: [Fixture.experience(id: "a")], baseCity: .taipei, now: sunday).isEmpty)
    }

    @Test func budget() {
        let items = [
            Fixture.experience(id: "1000", price: 1000),
            Fixture.experience(id: "1001", price: 1001),
            Fixture.experience(id: "1500", price: 1500)
        ]
        #expect(ids(ExperienceFilter(budget: .upTo1000), items) == ["1000"])
        #expect(ids(ExperienceFilter(budget: .upTo1500), items) == ["1000", "1001", "1500"])
    }

    @Test func guestAge() {
        let items = [
            Fixture.experience(id: "all", minAge: 0),
            Fixture.experience(id: "6+", minAge: 6),
            Fixture.experience(id: "12+", minAge: 12)
        ]
        #expect(ids(ExperienceFilter(guestAge: .under6), items) == ["all"])
        #expect(ids(ExperienceFilter(guestAge: .under12), items) == ["all", "6+"])
        #expect(ids(ExperienceFilter(guestAge: .adultsOnly), items) == ["all", "6+", "12+"])
    }

    @Test func timesOfDay() {
        let items = [
            Fixture.experience(id: "sunrise", startTimes: ["05:30"]),
            Fixture.experience(id: "both", startTimes: ["09:00", "17:30"]),
            Fixture.experience(id: "noon", startTimes: ["13:00"])
        ]
        #expect(ids(ExperienceFilter(timesOfDay: [.evening]), items) == ["both"])
        #expect(ids(ExperienceFilter(timesOfDay: [.earlyMorning, .afternoon]), items) == ["sunrise", "noon"])
    }

    @Test func partySizeDoesNotFilterYet() {
        let items = [Fixture.experience(id: "a"), Fixture.experience(id: "b")]
        let filter = ExperienceFilter(partySize: 10)
        #expect(ids(filter, items) == ["a", "b"])
        #expect(filter.activeCount == 1)
    }

    // MARK: Combined

    @Test func combinedCriteriaMustAllPass() {
        let items = [
            Fixture.experience(id: "match", vibe: .thrill, water: .river, swim: .basic, price: 900, startTimes: ["08:00"]),
            Fixture.experience(id: "tooPricey", vibe: .thrill, water: .river, swim: .basic, price: 1600, startTimes: ["08:00"]),
            Fixture.experience(id: "wrongTime", vibe: .thrill, water: .river, swim: .basic, price: 900, startTimes: ["14:00"]),
            Fixture.experience(id: "needsSwimmer", vibe: .thrill, water: .river, swim: .confident, price: 900, startTimes: ["08:00"]),
            Fixture.experience(id: "offSeason", vibe: .thrill, water: .river, swim: .basic, months: [6], price: 900, startTimes: ["08:00"])
        ]
        let filter = ExperienceFilter(
            vibe: .thrill,
            waterType: .river,
            swimAbility: .basic,
            travelLimit: .twoHours,
            date: .tomorrow,
            budget: .upTo1500,
            timesOfDay: [.morning]
        )
        #expect(ids(filter, items) == ["match"])
    }

    // MARK: activeCount

    @Test func activeCountCountsEveryCriterionButNotSort() {
        let everything = ExperienceFilter(
            vibe: .chill, length: .halfDay, waterType: .sea,
            swimAbility: .cannotSwim, travelLimit: .oneHour, date: .tomorrow,
            budget: .upTo1000, guestAge: .under3, partySize: 2,
            timesOfDay: [.morning, .evening], confirmedDeparturesOnly: true, sort: .priceLowToHigh
        )
        #expect(everything.activeCount == FilterCriterion.allCases.count)
        #expect(ExperienceFilter(sort: .nearestFirst).activeCount == 0)
        #expect(ExperienceFilter(swimAbility: .confident).activeCount == 0)
    }

    @Test func removingClearsOnlyThatCriterion() {
        let filter = ExperienceFilter(vibe: .thrill, budget: .upTo1000, sort: .priceLowToHigh)
        let removed = filter.removing(.budget)
        #expect(removed.budget == nil)
        #expect(removed.vibe == .thrill)
        #expect(removed.sort == .priceLowToHigh)
        #expect(ExperienceFilter(swimAbility: .basic).removing(.swim).swimAbility == .confident)
        #expect(ExperienceFilter(timesOfDay: [.morning]).removing(.timesOfDay).timesOfDay.isEmpty)
    }

    // MARK: Editing helpers

    @Test func partySizeSteps() {
        var filter = ExperienceFilter()
        filter.decrementPartySize()
        #expect(filter.partySize == nil)
        filter.incrementPartySize()
        #expect(filter.partySize == 1)
        filter.decrementPartySize()
        #expect(filter.partySize == nil)
        for _ in 0..<15 { filter.incrementPartySize() }
        #expect(filter.partySize == 10)
    }

    @Test func partySizeIsClamped() {
        #expect(ExperienceFilter(partySize: 0).partySize == 1)
        #expect(ExperienceFilter(partySize: 25).partySize == 10)
        var filter = ExperienceFilter()
        filter.partySize = 42
        #expect(filter.partySize == 10)
    }

    @Test func toggleTimeOfDay() {
        var filter = ExperienceFilter()
        filter.toggle(.morning)
        filter.toggle(.evening)
        filter.toggle(.morning)
        #expect(filter.timesOfDay == [.evening])
    }

    // MARK: Saved filters

    @Test func codableRoundTrip() throws {
        let filter = ExperienceFilter(
            vibe: .thrill, waterType: .river, swimAbility: .basic, travelLimit: .threeHours,
            date: .on(Fixture.day(2026, 12, 20)), budget: .upTo1500, guestAge: .under12,
            partySize: 4, timesOfDay: [.morning, .afternoon], sort: .nearestFirst
        )
        let data = try JSONEncoder().encode(filter)
        #expect(try JSONDecoder().decode(ExperienceFilter.self, from: data) == filter)
    }

    @Test func savedPastDateIsDropped() {
        let filter = ExperienceFilter(vibe: .chill, date: .on(Fixture.day(2026, 12, 6)), partySize: 2)
        let loaded = filter.droppingExpiredDate(now: Fixture.now)
        #expect(loaded.date == nil)
        #expect(loaded.vibe == .chill)
        #expect(loaded.partySize == 2)
    }

    @Test func savedTodayIsDropped() {
        let filter = ExperienceFilter(date: .on(Fixture.day(2026, 12, 7)))
        #expect(filter.droppingExpiredDate(now: Fixture.now).date == nil)
    }

    @Test func savedTomorrowIsKept() {
        let filter = ExperienceFilter(date: .on(Fixture.day(2026, 12, 8)))
        #expect(filter.droppingExpiredDate(now: Fixture.now) == filter)
    }

    @Test func normalizedClampsDecodedPartySize() throws {
        // Decoding skips didSet, so an out-of-range value survives until normalized.
        let encoded = try JSONSerialization.jsonObject(with: JSONEncoder().encode(ExperienceFilter(vibe: .chill)))
        var json = try #require(encoded as? [String: Any])
        json["partySize"] = 42
        let decoded = try JSONDecoder().decode(ExperienceFilter.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.partySize == 42)

        let normalized = decoded.normalized(now: Fixture.now)
        #expect(normalized.partySize == 10)
        #expect(normalized.vibe == .chill)

        json["partySize"] = 0
        let low = try JSONDecoder().decode(ExperienceFilter.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(low.normalized(now: Fixture.now).partySize == 1)
    }

    @Test func normalizedAlsoDropsExpiredDate() {
        let filter = ExperienceFilter(date: .on(Fixture.day(2026, 12, 7)), partySize: 3)
        #expect(filter.normalized(now: Fixture.now) == ExperienceFilter(partySize: 3))
    }

    @Test func savedHiddenPresetIsDropped() {
        let sunday = Fixture.date(2026, 12, 13, hour: 10)
        #expect(ExperienceFilter(date: .thisWeekend).droppingExpiredDate(now: sunday).date == nil)
        #expect(ExperienceFilter(date: .thisWeekend).droppingExpiredDate(now: Fixture.now).date == .thisWeekend)
        #expect(ExperienceFilter(date: .tomorrow).droppingExpiredDate(now: Fixture.now, minimumDaysAhead: 2).date == nil)
    }
}
