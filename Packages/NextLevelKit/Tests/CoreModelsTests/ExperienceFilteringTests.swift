import Foundation
import Testing
@testable import CoreModels

@Suite("Experience + filtering")
struct ExperienceFilteringTests {
    @Test func timesOfDayComeFromStartTimes() {
        let experience = Fixture.experience(id: "x", startTimes: ["06:30", "08:00", "09:30", "bad"])
        #expect(experience.timesOfDay == [.earlyMorning, .morning])
    }

    @Test func availableWhenAnyDayIsInSeason() {
        let winter = Fixture.experience(id: "w", months: [12, 1])
        #expect(winter.isAvailable(onAnyOf: [Fixture.day(2026, 12, 8)]))
        #expect(winter.isAvailable(onAnyOf: [Fixture.day(2026, 11, 30), Fixture.day(2026, 12, 1)]))
        #expect(!winter.isAvailable(onAnyOf: [Fixture.day(2027, 4, 1)]))
        #expect(!winter.isAvailable(onAnyOf: []))
    }

    @Test func notAvailableWithoutStartTimes() {
        let noDepartures = Fixture.experience(id: "n", startTimes: [])
        #expect(!noDepartures.isAvailable(onAnyOf: [Fixture.day(2026, 12, 8)]))
    }

    @Test func nextOpenMonthWrapsTheYear() {
        let summer = Fixture.experience(id: "s", months: Set(4...10))
        #expect(summer.nextOpenMonth(after: Fixture.now) == 4)
        #expect(summer.nextOpenMonth(after: Fixture.day(2026, 5, 1)) == 6)
    }

    @Test func nextOpenMonthIsNilWithoutSeason() {
        #expect(Fixture.experience(id: "e", months: []).nextOpenMonth(after: Fixture.now) == nil)
    }

    @Test func nextOpenMonthCanBeTheSameMonthNextYear() {
        #expect(Fixture.experience(id: "d", months: [12]).nextOpenMonth(after: Fixture.now) == 12)
    }
}
