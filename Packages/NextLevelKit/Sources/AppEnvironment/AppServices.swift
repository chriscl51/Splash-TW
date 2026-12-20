import SwiftUI
import CoreModels
import DataServices

/// Every service the screens use, in one value. Swap `.live` for a real backend
/// later without touching any feature module.
public struct AppServices: Sendable {
    public var experiences: any ExperienceRepository
    public var availability: any AvailabilityService
    public var payment: any PaymentService
    public var bookingPersistence: any BookingPersistence
    public var reminders: any ReminderScheduling

    public init(
        experiences: any ExperienceRepository,
        availability: any AvailabilityService,
        payment: any PaymentService,
        bookingPersistence: any BookingPersistence,
        reminders: any ReminderScheduling
    ) {
        self.experiences = experiences
        self.availability = availability
        self.payment = payment
        self.bookingPersistence = bookingPersistence
        self.reminders = reminders
    }

    /// What the app runs with today: sample catalogue, mock seats, demo payment,
    /// bookings saved on the device with SwiftData, real local notifications.
    public static let live = AppServices(
        experiences: SampleExperienceRepository(),
        availability: MockAvailabilityService(),
        payment: DemoPaymentService(),
        bookingPersistence: SwiftDataBookingPersistence(legacy: FileBookingPersistence()),
        reminders: LocalNotificationReminderScheduler()
    )

    /// For SwiftUI previews and tests: nothing is written to disk, no notifications.
    public static let preview = AppServices(
        experiences: SampleExperienceRepository(),
        availability: MockAvailabilityService(),
        payment: DemoPaymentService(delay: .milliseconds(300)),
        bookingPersistence: InMemoryBookingPersistence(),
        reminders: NoopReminderScheduler()
    )
}

// MARK: - Environment

private struct AppServicesKey: EnvironmentKey {
    static let defaultValue: AppServices = .preview
}

private struct AppLanguageKey: EnvironmentKey {
    static let defaultValue: AppLanguage = .en
}

private struct BaseCityKey: EnvironmentKey {
    static let defaultValue: BaseCity = .taipei
}

public extension EnvironmentValues {
    var appServices: AppServices {
        get { self[AppServicesKey.self] }
        set { self[AppServicesKey.self] = newValue }
    }

    var appLanguage: AppLanguage {
        get { self[AppLanguageKey.self] }
        set { self[AppLanguageKey.self] = newValue }
    }

    var baseCity: BaseCity {
        get { self[BaseCityKey.self] }
        set { self[BaseCityKey.self] = newValue }
    }
}
