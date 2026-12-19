import Foundation
import Observation
import CoreModels
import DataServices

/// The single source of truth for the visitor's bookings. Screens read it from
/// the environment (`@Environment(BookingStore.self)`).
@MainActor
@Observable
public final class BookingStore {
    public private(set) var bookings: [Booking] = []
    public private(set) var lastErrorDescription: String?

    private let persistence: any BookingPersistence
    private let reminders: any ReminderScheduling
    private var hasLoaded = false

    public init(persistence: any BookingPersistence, reminders: any ReminderScheduling) {
        self.persistence = persistence
        self.reminders = reminders
    }

    public static func preview(bookings: [Booking] = []) -> BookingStore {
        BookingStore(
            persistence: InMemoryBookingPersistence(bookings: bookings),
            reminders: NoopReminderScheduler()
        )
    }

    // MARK: Reading

    public var upcoming: [Booking] {
        let now = Date()
        return bookings
            .filter { $0.isUpcoming(now: now) }
            .sorted { $0.startDate < $1.startDate }
    }

    public var past: [Booking] {
        let now = Date()
        return bookings
            .filter { !$0.isUpcoming(now: now) }
            .sorted { $0.startDate > $1.startDate }
    }

    public func booking(id: UUID) -> Booking? {
        bookings.first { $0.id == id }
    }

    // MARK: Writing

    public func load() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        do {
            bookings = try await persistence.load()
        } catch {
            lastErrorDescription = String(describing: error)
        }
    }

    public func add(_ booking: Booking, language: AppLanguage) async {
        bookings.append(booking)
        await persist()
        await reminders.schedule(for: booking, language: language)
    }

    public func cancel(id: UUID) async {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { return }
        bookings[index].status = .cancelled
        await persist()
        await reminders.cancel(for: id)
    }

    public func reschedule(id: UUID, to slot: Slot, language: AppLanguage) async {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { return }
        bookings[index].day = slot.day
        bookings[index].startTime = slot.startTime
        let updated = bookings[index]
        await persist()
        await reminders.schedule(for: updated, language: language)
    }

    private func persist() async {
        do {
            try await persistence.save(bookings)
        } catch {
            lastErrorDescription = String(describing: error)
        }
    }
}
