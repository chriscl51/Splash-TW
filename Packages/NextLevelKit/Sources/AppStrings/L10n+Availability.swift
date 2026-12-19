import Foundation
import CoreModels

// Text for the next-bookable-departure line on feed cards.
public extension L10n {
    /// "Today" / "Tomorrow" / "Friday" / "Sun, Dec 20", in Taipei time.
    static func relativeDay(_ day: Date, now: Date, _ language: AppLanguage) -> String {
        switch RelativeDay.of(day, now: now) {
        case .today: return text(.dayToday, language)
        case .tomorrow: return text(.dayTomorrow, language)
        case .thisWeek(let date): return self.date(date, template: "EEEE", language)
        case .later(let date): return self.date(date, template: "MMMEd", language)
        }
    }

    /// "Next: Tomorrow 08:30"
    static func nextSlot(_ slot: Slot, now: Date, _ language: AppLanguage) -> String {
        format(.slotNext, language, relativeDay(slot.day, now: now, language), slot.startTime)
    }

    /// "3 left"
    static func seatsLeft(_ count: Int, _ language: AppLanguage) -> String {
        format(.bookingSeatsLeft, language, count)
    }
}
