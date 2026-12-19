import Foundation
import Testing
@testable import CoreModels

@Suite("BookingPrefill")
struct BookingPrefillTests {
    private let tomorrow = Fixture.day(2026, 12, 8)

    private func slot(_ time: String, remaining: Int, day: Date? = nil) -> Slot {
        Slot(experienceID: "x", day: day ?? tomorrow, startTime: time, capacity: 12, remaining: remaining)
    }

    @Test func prefillFromFilterAndSlot() {
        let prefill = BookingPrefill.make(from: ExperienceFilter(date: .tomorrow, partySize: 2), nextSlot: slot("08:30", remaining: 5))
        #expect(prefill == BookingPrefill(day: tomorrow, startTime: "08:30", guests: 2))
    }

    @Test func emptyWhenNothingWasChosen() {
        let prefill = BookingPrefill.make(from: ExperienceFilter(), nextSlot: nil)
        #expect(prefill == .empty)
        #expect(prefill.isEmpty)
    }

    @Test func guestsWithoutSlotAndSlotWithoutGuests() {
        #expect(BookingPrefill.make(from: ExperienceFilter(partySize: 3), nextSlot: nil) == BookingPrefill(day: nil, startTime: nil, guests: 3))
        #expect(BookingPrefill.make(from: ExperienceFilter(), nextSlot: slot("09:00", remaining: 4)) == BookingPrefill(day: tomorrow, startTime: "09:00", guests: nil))
    }

    @Test func matchingSlotNeedsSameDayTimeAndSeats() {
        let slots = [slot("08:30", remaining: 1), slot("13:00", remaining: 6), slot("08:30", remaining: 6, day: Fixture.day(2026, 12, 9))]
        let prefill = BookingPrefill(day: tomorrow, startTime: "13:00", guests: 2)
        #expect(prefill.matchingSlot(in: slots) == slots[1])
        // Still offered, but not enough seats left for the group: fall back.
        #expect(BookingPrefill(day: tomorrow, startTime: "08:30", guests: 2).matchingSlot(in: slots) == nil)
        // Gone.
        #expect(BookingPrefill(day: tomorrow, startTime: "17:00", guests: 2).matchingSlot(in: slots) == nil)
        #expect(BookingPrefill.empty.matchingSlot(in: slots) == nil)
    }
}
