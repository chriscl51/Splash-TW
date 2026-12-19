import Foundation
import CoreModels

// Every service is a protocol so a real backend, payment provider or calendar
// can replace the demo version without touching any screen.

public protocol ExperienceRepository: Sendable {
    func allExperiences() async throws -> [Experience]
    func experience(id: String) async throws -> Experience?
}

public protocol AvailabilityService: Sendable {
    /// Departures from the day after `start` for `days` days.
    func slots(for experience: Experience, from start: Date, days: Int) async throws -> [Slot]
}

public protocol PaymentService: Sendable {
    func pay(amount: Int, reference: String) async throws -> PaymentReceipt
}

public protocol BookingPersistence: Sendable {
    func load() async throws -> [Booking]
    func save(_ bookings: [Booking]) async throws
}

public protocol ReminderScheduling: Sendable {
    func schedule(for booking: Booking, language: AppLanguage) async
    func cancel(for bookingID: UUID) async
}
