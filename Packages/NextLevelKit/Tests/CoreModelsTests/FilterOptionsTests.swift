import Foundation
import Testing
@testable import CoreModels

@Suite("Filter options")
struct FilterOptionsTests {
    // MARK: DateChoice

    @Test("This weekend for every day of the week", arguments: [
        // Mon 7 … Fri 11 → Sat 12 + Sun 13
        (7, [12, 13]), (8, [12, 13]), (9, [12, 13]), (10, [12, 13]), (11, [12, 13]),
        // Saturday: no same-day booking, so Sunday only
        (12, [13]),
        // Sunday: nothing bookable is left this weekend
        (13, [])
    ])
    func thisWeekend(today: Int, expected: [Int]) {
        let now = Fixture.date(2026, 12, today, hour: 10)
        let days = DateChoice.thisWeekend.resolvedDays(now: now)
        #expect(days == expected.map { Fixture.day(2026, 12, $0) })
    }

    @Test func weekendAcrossYearEnd() {
        // Thursday 31 Dec 2026 → Sat 2 + Sun 3 Jan 2027
        let now = Fixture.date(2026, 12, 31, hour: 22)
        #expect(DateChoice.thisWeekend.resolvedDays(now: now) == [Fixture.day(2027, 1, 2), Fixture.day(2027, 1, 3)])
    }

    @Test func tomorrowAcrossYearEnd() {
        let now = Fixture.date(2026, 12, 31, hour: 23)
        #expect(DateChoice.tomorrow.resolvedDays(now: now) == [Fixture.day(2027, 1, 1)])
    }

    @Test func tomorrowIsEmptyWhenTwoDaysAheadAreRequired() {
        #expect(DateChoice.tomorrow.resolvedDays(now: Fixture.now) == [Fixture.day(2026, 12, 8)])
        #expect(DateChoice.tomorrow.resolvedDays(now: Fixture.now, minimumDaysAhead: 2).isEmpty)
    }

    @Test func pickedDateIsNormalisedAndNeverToday() {
        #expect(DateChoice.on(Fixture.date(2026, 12, 9, hour: 15)).resolvedDays(now: Fixture.now) == [Fixture.day(2026, 12, 9)])
        #expect(DateChoice.on(Fixture.date(2026, 12, 7, hour: 18)).resolvedDays(now: Fixture.now).isEmpty)
        #expect(DateChoice.on(Fixture.day(2026, 12, 1)).resolvedDays(now: Fixture.now).isEmpty)
    }

    @Test func resolutionUsesTaipeiDayNotUTC() {
        // 23:00 on Monday in Taipei is 15:00 UTC; the day must still be Monday.
        let lateMonday = Fixture.date(2026, 12, 7, hour: 23)
        #expect(DateChoice.tomorrow.resolvedDays(now: lateMonday) == [Fixture.day(2026, 12, 8)])
    }

    // MARK: Available date options

    @Test func availableOptionsOnWeekdaysAndSaturday() {
        #expect(DateChoice.availableOptions(now: Fixture.now) == [.tomorrow, .thisWeekend])
        #expect(DateChoice.availableOptions(now: Fixture.date(2026, 12, 12, hour: 10)) == [.tomorrow, .thisWeekend])
    }

    @Test func availableOptionsHideWeekendOnSunday() {
        #expect(DateChoice.availableOptions(now: Fixture.date(2026, 12, 13, hour: 10)) == [.tomorrow])
    }

    @Test func availableOptionsHideTomorrowWhenTwoDaysAheadAreRequired() {
        #expect(DateChoice.availableOptions(now: Fixture.now, minimumDaysAhead: 2) == [.thisWeekend])
        // Saturday with 2 days ahead: earliest is Monday, so both presets disappear.
        #expect(DateChoice.availableOptions(now: Fixture.date(2026, 12, 12, hour: 10), minimumDaysAhead: 2).isEmpty)
    }

    @Test func pickableRangeStartsTomorrowAndEndsNinetyDaysAhead() {
        let range = DateChoice.pickableRange(now: Fixture.now)
        #expect(range.lowerBound == Fixture.day(2026, 12, 8))
        #expect(range.upperBound == Fixture.day(2027, 3, 7))
    }

    @Test func calendarDayFallsBackToEarliestBookableDay() {
        #expect(DateChoice.calendarDay(for: nil, now: Fixture.now) == Fixture.day(2026, 12, 8))
        #expect(DateChoice.calendarDay(for: .thisWeekend, now: Fixture.now) == Fixture.day(2026, 12, 8))
        #expect(DateChoice.calendarDay(for: .on(Fixture.day(2026, 12, 20)), now: Fixture.now) == Fixture.day(2026, 12, 20))
        #expect(DateChoice.calendarDay(for: .on(Fixture.day(2026, 12, 1)), now: Fixture.now) == Fixture.day(2026, 12, 8))
    }

    // MARK: TimeOfDay

    @Test("Time of day boundaries", arguments: [
        ("00:00", TimeOfDay.earlyMorning), ("06:59", .earlyMorning),
        ("07:00", .morning), ("11:59", .morning),
        ("12:00", .afternoon), ("16:59", .afternoon),
        ("17:00", .evening), ("23:59", .evening)
    ])
    func timeOfDay(startTime: String, expected: TimeOfDay) {
        #expect(TimeOfDay.from(startTime: startTime) == expected)
    }

    @Test(arguments: ["", "9", "24:00", "12:60", "ab:cd", "07:00:00"])
    func invalidStartTimes(startTime: String) {
        #expect(TimeOfDay.from(startTime: startTime) == nil)
    }

    // MARK: Other options

    @Test func swimAbility() {
        #expect(SwimAbility.cannotSwim.allows(.none))
        #expect(!SwimAbility.cannotSwim.allows(.basic))
        #expect(!SwimAbility.cannotSwim.allows(.confident))
        #expect(SwimAbility.basic.allows(.none))
        #expect(SwimAbility.basic.allows(.basic))
        #expect(!SwimAbility.basic.allows(.confident))
        #expect(SwimLevel.allCases.allSatisfy(SwimAbility.confident.allows))
    }

    @Test func guestAgeUsesYoungestAge() {
        #expect(GuestAgeGroup.allCases.map(\.youngestAge) == [18, 11, 5, 2])
        #expect(GuestAgeGroup.under6.allows(minAge: 5))
        #expect(!GuestAgeGroup.under6.allows(minAge: 6))
        #expect(GuestAgeGroup.adultsOnly.allows(minAge: 18))
    }

    @Test func limits() {
        #expect(BudgetLimit.allCases.map(\.maxPrice) == [1000, 1500])
        #expect(TravelLimit.allCases.map(\.minutes) == [60, 120, 180])
    }
}
