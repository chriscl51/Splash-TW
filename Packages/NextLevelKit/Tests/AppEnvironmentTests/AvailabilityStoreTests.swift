import Foundation
import Testing
@testable import AppEnvironment
import CoreModels
import DataServices

/// Serves fixed slots and counts calls, so caching can be checked.
private actor StubAvailability: AvailabilityService {
    private let slotsByID: [String: [Slot]]
    private(set) var calls: [String] = []

    init(_ slotsByID: [String: [Slot]]) {
        self.slotsByID = slotsByID
    }

    func slots(for experience: Experience, from start: Date, days: Int) async throws -> [Slot] {
        calls.append(experience.id)
        return slotsByID[experience.id] ?? []
    }
}

@MainActor
@Suite("AvailabilityStore")
struct AvailabilityStoreTests {
    private let now = TaipeiTime.calendar.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 10)) ?? Date()

    private func day(_ offset: Int) -> Date {
        let today = TaipeiTime.calendar.startOfDay(for: now)
        return TaipeiTime.calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }

    private func experience(_ id: String) -> Experience {
        let text = LocalizedText(en: id, zh: id, ja: id, ko: id)
        return Experience(
            id: id, title: text, tagline: text, summary: text, heroImage: "h", galleryImages: [],
            vibe: .chill, length: .halfDay, waterType: .sea, swimLevel: .none,
            travelMinutes: [.taipei: 60], bestMonths: Set(1...12), durationHours: 3,
            priceFrom: 1000, minAge: 0, startTimes: ["09:00"],
            itinerary: [], included: [], bring: [], goodFor: [],
            place: text, regionHint: text, meetingPoint: text
        )
    }

    @Test func loadsNextSlotsAndRecomputesForNewCriteriaFromCache() async {
        let busy = Slot(experienceID: "a", day: day(1), startTime: "09:00", capacity: 10, remaining: 1)
        let roomy = Slot(experienceID: "a", day: day(2), startTime: "09:00", capacity: 10, remaining: 6)
        let service = StubAvailability(["a": [busy, roomy], "b": []])
        let store = AvailabilityStore(service: service)
        let items = [experience("a"), experience("b")]

        #expect(store.status(for: "a") == .unknown)

        await store.refresh(.init(experiences: items, filter: ExperienceFilter(), now: now))
        #expect(store.nextSlot(for: "a") == busy)
        #expect(store.status(for: "b") == NextSlotStatus.none)
        #expect(store.unavailableIDs == ["b"])
        #expect(store.nextAvailableDates == ["a": busy.startDate])

        // A party of two skips the nearly-full departure, without loading again.
        await store.refresh(.init(experiences: items, filter: ExperienceFilter(partySize: 2), now: now))
        #expect(store.nextSlot(for: "a") == roomy)
        #expect(await service.calls.sorted() == ["a", "b"])
    }

    @Test func chosenDateLimitsTheNextSlot() async {
        let tomorrow = Slot(experienceID: "a", day: day(1), startTime: "09:00", capacity: 10, remaining: 5)
        let store = AvailabilityStore(service: StubAvailability(["a": [tomorrow]]))
        let filter = ExperienceFilter(date: .on(day(3)))

        await store.refresh(.init(experiences: [experience("a")], filter: filter, now: now))
        #expect(store.status(for: "a") == NextSlotStatus.none)
    }

    @Test func requestCoversChosenDatesBeyondTheDefaultWindow() {
        let far = AvailabilityStore.Request(experiences: [], filter: ExperienceFilter(date: .on(day(30))), now: now)
        #expect(far.windowDays == 30)
        let near = AvailabilityStore.Request(experiences: [], filter: ExperienceFilter(date: .tomorrow), now: now)
        #expect(near.windowDays == AvailabilityStore.windowDays)
    }

    @Test func skipsTodaysDeparturesThatStartTooSoon() async {
        // now is 10:00: a 10:30 departure today is within the hour, 15:00 is fine.
        let tooSoon = Slot(experienceID: "a", day: day(0), startTime: "10:30", capacity: 10, remaining: 5)
        let later = Slot(experienceID: "a", day: day(0), startTime: "15:00", capacity: 10, remaining: 5)
        let store = AvailabilityStore(service: StubAvailability(["a": [tooSoon, later]]))

        await store.refresh(.init(experiences: [experience("a")], filter: ExperienceFilter(), now: now))
        #expect(store.nextSlot(for: "a") == later)
    }
}
