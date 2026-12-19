import Foundation
import Testing
@testable import CoreModels

@Suite("SlotSummary and RelativeDay")
struct SlotSummaryTests {
    private func slot(_ day: Int, _ time: String, remaining: Int) -> Slot {
        Slot(experienceID: "x", day: Fixture.day(2026, 12, day), startTime: time, capacity: 12, remaining: remaining)
    }

    // MARK: nextAvailable

    @Test func earliestSlotWins() {
        let slots = [slot(9, "08:00", remaining: 5), slot(8, "14:00", remaining: 5), slot(8, "09:00", remaining: 5)]
        let next = SlotSummary.nextAvailable(in: slots, partySize: nil, days: nil, timesOfDay: [])
        #expect(next == slot(8, "09:00", remaining: 5))
    }

    @Test func partySizeLargerThanRemainingSkipsTheSlot() {
        let slots = [slot(8, "09:00", remaining: 1), slot(8, "14:00", remaining: 0), slot(9, "09:00", remaining: 4)]
        #expect(SlotSummary.nextAvailable(in: slots, partySize: 2, days: nil, timesOfDay: []) == slot(9, "09:00", remaining: 4))
        #expect(SlotSummary.nextAvailable(in: slots, partySize: 5, days: nil, timesOfDay: []) == nil)
        // Not set means one seat; sold-out departures never count.
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: nil, timesOfDay: []) == slot(8, "09:00", remaining: 1))
    }

    @Test func limitedToDays() {
        let slots = [slot(8, "09:00", remaining: 5), slot(12, "09:00", remaining: 5), slot(13, "09:00", remaining: 5)]
        let weekend = [Fixture.day(2026, 12, 12), Fixture.day(2026, 12, 13)]
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: weekend, timesOfDay: []) == slot(12, "09:00", remaining: 5))
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: [], timesOfDay: []) == nil)
    }

    @Test func limitedToTimesOfDay() {
        let slots = [slot(8, "06:30", remaining: 5), slot(8, "13:00", remaining: 5), slot(9, "17:30", remaining: 5)]
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: nil, timesOfDay: [.evening]) == slot(9, "17:30", remaining: 5))
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: nil, timesOfDay: [.afternoon, .evening]) == slot(8, "13:00", remaining: 5))
        #expect(SlotSummary.nextAvailable(in: slots, partySize: nil, days: nil, timesOfDay: [.morning]) == nil)
    }

    @Test func allLimitsTogether() {
        let slots = [
            slot(8, "09:00", remaining: 2),   // too few seats
            slot(8, "14:00", remaining: 6),   // wrong time
            slot(9, "09:00", remaining: 6),   // wrong day
            slot(8, "10:30", remaining: 3)
        ]
        let next = SlotSummary.nextAvailable(in: slots, partySize: 3, days: [Fixture.day(2026, 12, 8)], timesOfDay: [.morning])
        #expect(next == slot(8, "10:30", remaining: 3))
    }

    @Test func lowAvailability() {
        #expect(SlotSummary.isLowAvailability(slot(8, "09:00", remaining: 3)))
        #expect(!SlotSummary.isLowAvailability(slot(8, "09:00", remaining: 4)))
    }

    // MARK: cardLine

    @Test func cardLine() {
        let low = slot(8, "09:00", remaining: 2)
        let plenty = slot(8, "09:00", remaining: 9)
        #expect(SlotSummary.cardLine(status: .available(low), season: .inSeason) == .next(low, isLow: true))
        #expect(SlotSummary.cardLine(status: .available(plenty), season: .inSeason) == .next(plenty, isLow: false))
        #expect(SlotSummary.cardLine(status: .none, season: .inSeason) == .fullyBooked)
        #expect(SlotSummary.cardLine(status: .unknown, season: .inSeason) == .hidden)
        // Out of season the card already says when it opens.
        #expect(SlotSummary.cardLine(status: .none, season: .outOfSeason(opensInMonth: 4)) == .hidden)
    }

    // MARK: RelativeDay

    @Test func relativeDay() {
        #expect(RelativeDay.of(Fixture.date(2026, 12, 7, hour: 20), now: Fixture.now) == .today)
        #expect(RelativeDay.of(Fixture.day(2026, 12, 8), now: Fixture.now) == .tomorrow)
        #expect(RelativeDay.of(Fixture.day(2026, 12, 13), now: Fixture.now) == .thisWeek(Fixture.day(2026, 12, 13)))
        #expect(RelativeDay.of(Fixture.day(2026, 12, 14), now: Fixture.now) == .later(Fixture.day(2026, 12, 14)))
        #expect(RelativeDay.of(Fixture.day(2027, 1, 1), now: Fixture.date(2026, 12, 31, hour: 23)) == .tomorrow)
    }
}
