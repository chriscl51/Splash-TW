import Foundation

/// Whether a departure has enough booked guests to run.
public enum SlotGroupStatus: Hashable, Sendable {
    case confirmed
    case needsMore(Int)

    public static func make(slot: Slot, minGuestsToRun: Int) -> SlotGroupStatus {
        let booked = max(slot.capacity - slot.remaining, 0)
        let minimum = max(minGuestsToRun, 1)
        return booked >= minimum ? .confirmed : .needsMore(minimum - booked)
    }

    public static func afterBooking(_ guests: Int, slot: Slot, minGuestsToRun: Int) -> SlotGroupStatus {
        let updated = Slot(experienceID: slot.experienceID, day: slot.day, startTime: slot.startTime, capacity: slot.capacity, remaining: max(slot.remaining - max(guests, 0), 0))
        return make(slot: updated, minGuestsToRun: minGuestsToRun)
    }
}
