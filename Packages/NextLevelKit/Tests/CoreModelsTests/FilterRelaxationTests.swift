import Foundation
import Testing
@testable import CoreModels

@Suite("FilterRelaxation")
struct FilterRelaxationTests {
    private func suggestion(_ filter: ExperienceFilter, _ items: [Experience], now: Date = Fixture.now) -> FilterRelaxation.Suggestion? {
        FilterRelaxation.suggestion(filter: filter, experiences: items, baseCity: .taipei, now: now)
    }

    @Test func picksTheRemovalThatBringsBackMost() {
        let items = [
            Fixture.experience(id: "thrill1", vibe: .thrill, price: 1500),
            Fixture.experience(id: "thrill2", vibe: .thrill, price: 1400),
            Fixture.experience(id: "cheapChill", vibe: .chill, price: 900)
        ]
        let filter = ExperienceFilter(vibe: .thrill, budget: .upTo1000)
        #expect(suggestion(filter, items) == FilterRelaxation.Suggestion(criterion: .budget, resultCount: 2))
    }

    @Test func nilWhenThereAreResults() {
        let items = [Fixture.experience(id: "a", vibe: .thrill)]
        #expect(suggestion(ExperienceFilter(vibe: .thrill), items) == nil)
    }

    @Test func nilWhenNoSingleRemovalHelps() {
        let items = [Fixture.experience(id: "chillSea", vibe: .chill, water: .sea)]
        let filter = ExperienceFilter(vibe: .thrill, waterType: .river)
        #expect(suggestion(filter, items) == nil)
    }

    @Test func nilWithNoActiveCriteria() {
        #expect(suggestion(ExperienceFilter(), []) == nil)
    }

    @Test func sundayWeekendSuggestsRemovingTheDate() {
        let sunday = Fixture.date(2026, 12, 13, hour: 10)
        let items = [Fixture.experience(id: "a"), Fixture.experience(id: "b")]
        let filter = ExperienceFilter(date: .thisWeekend)
        #expect(suggestion(filter, items, now: sunday) == FilterRelaxation.Suggestion(criterion: .date, resultCount: 2))
    }

    @Test func tiesGoToTheFirstCriterion() {
        // Removing the budget brings back "pricyThrill", removing the vibe brings back
        // "cheapChill": one each, and budget comes first in FilterCriterion.
        let items = [
            Fixture.experience(id: "pricyThrill", vibe: .thrill, price: 2000),
            Fixture.experience(id: "cheapChill", vibe: .chill, price: 900)
        ]
        let filter = ExperienceFilter(vibe: .thrill, budget: .upTo1000)
        #expect(suggestion(filter, items) == FilterRelaxation.Suggestion(criterion: .budget, resultCount: 1))
    }
}
