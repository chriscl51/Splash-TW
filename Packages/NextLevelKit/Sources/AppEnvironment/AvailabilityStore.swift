import Foundation
import Observation
import CoreModels
import DataServices

/// Next bookable departure per experience for the Discover feed. Loads through the
/// availability service in the background, so cards render first and the slot line
/// appears once its data is in. Screens read it from the environment.
@MainActor
@Observable
public final class AvailabilityStore {
    /// Days ahead loaded when no later date is chosen.
    public nonisolated static let windowDays = 14

    /// Everything a refresh depends on. Use it as the `task(id:)` key so a new
    /// filter cancels the previous load. `now` is left out of equality, so the
    /// clock alone never restarts a load.
    public struct Request: Hashable, Sendable {
        public let experiences: [Experience]
        /// Start of today in Asia/Taipei; slots load from today (hot springs) or tomorrow.
        public let startDay: Date
        /// Covers the 14-day window and any chosen date further out.
        public let windowDays: Int
        public let days: [Date]?
        public let partySize: Int?
        public let timesOfDay: Set<TimeOfDay>
        /// Today's departures that start too soon are skipped (hot springs can be booked same day).
        public let now: Date

        public init(experiences: [Experience], filter: ExperienceFilter, now: Date) {
            let calendar = TaipeiTime.calendar
            let today = calendar.startOfDay(for: now)
            let days = filter.date?.resolvedDays(now: now)
            let lastChosenOffset = days?.last.flatMap { calendar.dateComponents([.day], from: today, to: $0).day } ?? 0

            self.experiences = experiences
            self.startDay = today
            self.windowDays = max(AvailabilityStore.windowDays, lastChosenOffset)
            self.days = days
            self.partySize = filter.partySize
            self.timesOfDay = filter.timesOfDay
            self.now = now
        }

        public static func == (lhs: Request, rhs: Request) -> Bool {
            lhs.experiences == rhs.experiences && lhs.startDay == rhs.startDay
                && lhs.windowDays == rhs.windowDays && lhs.days == rhs.days
                && lhs.partySize == rhs.partySize && lhs.timesOfDay == rhs.timesOfDay
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(experiences)
            hasher.combine(startDay)
            hasher.combine(windowDays)
            hasher.combine(days)
            hasher.combine(partySize)
            hasher.combine(timesOfDay)
        }
    }

    private struct CacheEntry {
        let startDay: Date
        let windowDays: Int
        let slots: [Slot]

        func covers(_ request: Request) -> Bool {
            startDay == request.startDay && windowDays >= request.windowDays
        }
    }

    public private(set) var statuses: [String: NextSlotStatus] = [:]

    private let service: any AvailabilityService
    private var cache: [String: CacheEntry] = [:]

    public init(service: any AvailabilityService) {
        self.service = service
    }

    // MARK: Reading

    public func status(for id: String) -> NextSlotStatus {
        statuses[id] ?? .unknown
    }

    public func nextSlot(for id: String) -> Slot? {
        status(for: id).slot
    }

    /// For `.soonestAvailable` sorting.
    public var nextAvailableDates: [String: Date] {
        statuses.compactMapValues { $0.slot?.startDate }
    }

    /// Loaded, with no departure that fits: hidden from the feed while a date is chosen.
    public var unavailableIDs: Set<String> {
        Set(statuses.compactMap { $0.value == .none ? $0.key : nil })
    }

    // MARK: Loading

    /// Updates statuses from the cache right away, then loads what's missing concurrently.
    /// Cancelling the calling task (a newer request) stops it before it publishes.
    public func refresh(_ request: Request) async {
        publish(request)

        let missing = request.experiences.filter { cache[$0.id]?.covers(request) != true }
        guard !missing.isEmpty else { return }

        let loaded = await Self.load(missing, from: request.startDay, days: request.windowDays, service: service)
        guard !Task.isCancelled else { return }

        for (id, slots) in loaded {
            cache[id] = CacheEntry(startDay: request.startDay, windowDays: request.windowDays, slots: slots)
        }
        publish(request)
    }

    private func publish(_ request: Request) {
        var next: [String: NextSlotStatus] = [:]
        for experience in request.experiences {
            guard let entry = cache[experience.id], entry.covers(request) else {
                next[experience.id] = .unknown
                continue
            }
            let slot = SlotSummary.nextAvailable(
                in: entry.slots.filter { BookingRules.isStillBookable($0, now: request.now) },
                partySize: request.partySize,
                days: request.days,
                timesOfDay: request.timesOfDay
            )
            next[experience.id] = slot.map(NextSlotStatus.available) ?? NextSlotStatus.none
        }
        if next != statuses {
            statuses = next
        }
    }

    /// One child task per experience. Failures are left out, so those cards stay `.unknown`.
    private nonisolated static func load(
        _ experiences: [Experience],
        from start: Date,
        days: Int,
        service: any AvailabilityService
    ) async -> [String: [Slot]] {
        await withTaskGroup(of: (String, [Slot]?).self) { group in
            for experience in experiences {
                group.addTask {
                    (experience.id, try? await service.slots(for: experience, from: start, days: days))
                }
            }
            var result: [String: [Slot]] = [:]
            for await (id, slots) in group {
                if let slots { result[id] = slots }
            }
            return result
        }
    }
}
