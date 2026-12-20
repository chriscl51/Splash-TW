import Foundation
import SwiftData
import CoreModels

/// One saved booking in SwiftData. The fields you would query or sort by are real
/// columns; the full `Booking` is kept as encoded data so every field survives.
@Model
public final class StoredBooking {
    @Attribute(.unique) public var id: UUID
    /// Keeps the order the app saved them in.
    public var position: Int
    public var experienceID: String
    public var day: Date
    public var startTime: String
    public var status: String
    public var payload: Data

    init(_ booking: Booking, position: Int) throws {
        id = booking.id
        self.position = position
        experienceID = booking.experienceID
        day = booking.day
        startTime = booking.startTime
        status = booking.status.rawValue
        payload = try JSONEncoder().encode(booking)
    }

    func update(from booking: Booking, position: Int) throws {
        self.position = position
        day = booking.day
        startTime = booking.startTime
        status = booking.status.rawValue
        payload = try JSONEncoder().encode(booking)
    }

    func booking() throws -> Booking {
        try JSONDecoder().decode(Booking.self, from: payload)
    }
}

/// Saves bookings with SwiftData. On first use it imports anything an older
/// version saved as JSON (`legacy`), so existing trips are kept. The JSON file
/// itself is left in place as a backup.
public actor SwiftDataBookingPersistence: BookingPersistence, ModelActor {
    public nonisolated let modelContainer: ModelContainer
    public nonisolated let modelExecutor: any ModelExecutor
    private let legacy: (any BookingPersistence)?
    private var checkedLegacy = false

    /// `inMemory` is for tests: nothing is written to disk.
    public init(inMemory: Bool = false, legacy: (any BookingPersistence)? = nil) {
        // Each in-memory store gets its own name so parallel tests never share one.
        let name = inMemory ? "Bookings-\(UUID().uuidString)" : "Bookings"
        let configuration = ModelConfiguration(name, isStoredInMemoryOnly: inMemory)
        let container: ModelContainer
        do {
            container = try ModelContainer(for: StoredBooking.self, configurations: configuration)
        } catch {
            // If the store on disk can't be opened, keep the app usable for this session.
            let fallback = ModelConfiguration("Bookings-fallback", isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: StoredBooking.self, configurations: fallback)
        }
        modelContainer = container
        modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(container))
        self.legacy = legacy
    }

    public func load() async throws -> [Booking] {
        try await importLegacyIfNeeded()
        let descriptor = FetchDescriptor<StoredBooking>(sortBy: [SortDescriptor(\.position)])
        return try modelContext.fetch(descriptor).map { try $0.booking() }
    }

    public func save(_ bookings: [Booking]) async throws {
        checkedLegacy = true
        try write(bookings)
    }

    private func write(_ bookings: [Booking]) throws {
        let existing = try modelContext.fetch(FetchDescriptor<StoredBooking>())
        var byID = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for (position, booking) in bookings.enumerated() {
            if let stored = byID.removeValue(forKey: booking.id) {
                try stored.update(from: booking, position: position)
            } else {
                modelContext.insert(try StoredBooking(booking, position: position))
            }
        }
        // Whatever is left was removed by the app.
        for leftover in byID.values {
            modelContext.delete(leftover)
        }
        try modelContext.save()
    }

    /// Runs once: copies JSON-saved bookings in when SwiftData is still empty.
    private func importLegacyIfNeeded() async throws {
        guard !checkedLegacy else { return }
        checkedLegacy = true
        guard let legacy, try modelContext.fetchCount(FetchDescriptor<StoredBooking>()) == 0 else { return }
        let old = try await legacy.load()
        if !old.isEmpty {
            try write(old)
        }
    }
}
