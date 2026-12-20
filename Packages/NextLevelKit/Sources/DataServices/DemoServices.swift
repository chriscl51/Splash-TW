import Foundation
import CoreModels

// MARK: - Experiences

/// Serves the bundled sample catalogue.
public struct SampleExperienceRepository: ExperienceRepository {
    private let experiences: [Experience]

    public init(experiences: [Experience] = SampleExperiences.all) {
        self.experiences = experiences
    }

    public func allExperiences() async throws -> [Experience] {
        experiences
    }

    public func experience(id: String) async throws -> Experience? {
        experiences.first { $0.id == id }
    }
}

// MARK: - Availability

/// Generates believable, repeatable seat counts: the same experience and day
/// always give the same result, so screens and tests are stable.
public struct MockAvailabilityService: AvailabilityService {
    public init() {}

    public func slots(for experience: Experience, from start: Date, days: Int) async throws -> [Slot] {
        Self.makeSlots(for: experience, from: start, days: days)
    }

    public static func makeSlots(for experience: Experience, from start: Date, days: Int) -> [Slot] {
        let calendar = TaipeiTime.calendar
        let today = calendar.startOfDay(for: start)
        var result: [Slot] = []

        // Hot springs start today (offset 0); everything else tomorrow.
        for offset in BookingRules.minimumDaysAhead(for: experience)...max(days, 1) {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let month = calendar.component(.month, from: day)
            guard experience.isInSeason(month: month) else { continue }

            for time in experience.startTimes {
                let seed = stableHash("\(experience.id)|\(offset)|\(calendar.component(.day, from: day))|\(time)")
                let capacity = 8 + Int(seed % 5) * 2
                // Roughly one departure in seven is sold out.
                let remaining = seed % 7 == 0 ? 0 : 1 + Int((seed / 7) % UInt64(capacity))
                let slot = Slot(
                    experienceID: experience.id,
                    day: day,
                    startTime: time,
                    capacity: capacity,
                    remaining: remaining
                )
                // Today's departures that start too soon (or already left) are not offered.
                if offset == 0 && !BookingRules.isStillBookable(slot, now: start) { continue }
                result.append(slot)
            }
        }
        return result
    }

    /// FNV-1a. `hashValue` is randomised per launch, so it can't be used here.
    static func stableHash(_ text: String) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }
}

// MARK: - Payment

/// Pretends to charge. Replace with a real provider (Apple Pay via a payment
/// processor) behind the same protocol.
public struct DemoPaymentService: PaymentService {
    public enum Failure: Error { case declined }

    private let delay: Duration
    private let shouldFail: Bool

    public init(delay: Duration = .milliseconds(900), shouldFail: Bool = false) {
        self.delay = delay
        self.shouldFail = shouldFail
    }

    public func pay(amount: Int, reference: String) async throws -> PaymentReceipt {
        try await Task.sleep(for: delay)
        if shouldFail { throw Failure.declined }
        return PaymentReceipt(
            reference: "DEMO-\(reference)-\(UUID().uuidString.prefix(8))",
            amount: amount,
            paidAt: Date(),
            isDemo: true
        )
    }
}

// MARK: - Persistence

/// Saves bookings as JSON in Application Support.
public actor FileBookingPersistence: BookingPersistence {
    private let fileURL: URL

    public init(fileName: String = "bookings.json") {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        fileURL = base
            .appendingPathComponent("NextLevelEX", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    public func load() throws -> [Booking] {
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else {
            return []
        }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([Booking].self, from: data)
    }

    public func save(_ bookings: [Booking]) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(bookings)
        try data.write(to: fileURL, options: .atomic)
    }
}

/// For previews and tests.
public actor InMemoryBookingPersistence: BookingPersistence {
    private var bookings: [Booking]

    public init(bookings: [Booking] = []) {
        self.bookings = bookings
    }

    public func load() -> [Booking] {
        bookings
    }

    public func save(_ bookings: [Booking]) {
        self.bookings = bookings
    }
}

// MARK: - Reminders

public struct NoopReminderScheduler: ReminderScheduling {
    public init() {}
    public func schedule(for booking: Booking, language: AppLanguage) async {}
    public func cancel(for bookingID: UUID) async {}
}
