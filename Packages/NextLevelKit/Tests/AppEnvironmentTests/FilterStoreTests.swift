import Foundation
import Testing
@testable import AppEnvironment
import CoreModels

@MainActor
@Suite("FilterStore")
struct FilterStoreTests {
    /// Each test gets its own throwaway defaults domain.
    private let defaults: UserDefaults
    private let suiteName = "FilterStoreTests.\(UUID().uuidString)"

    /// Monday 2026-12-07, 10:00 in Asia/Taipei.
    private let now = TaipeiTime.calendar.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 10)) ?? Date()

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    private func day(_ offset: Int) -> Date {
        let today = TaipeiTime.calendar.startOfDay(for: now)
        return TaipeiTime.calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }

    @Test func startsWithDefaultFilterWhenNothingSaved() {
        #expect(FilterStore(defaults: defaults, now: now).filter == ExperienceFilter())
    }

    @Test func roundTrip() {
        let saved = ExperienceFilter(
            vibe: .thrill, swimAbility: .basic, travelLimit: .twoHours,
            date: .on(day(3)), budget: .upTo1500, guestAge: .under6,
            partySize: 2, timesOfDay: [.morning], sort: .priceLowToHigh
        )
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = saved
        store.save()

        #expect(FilterStore(defaults: defaults, now: now).filter == saved)
    }

    @Test func pastDateIsDroppedOnLoad() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(vibe: .chill, date: .on(day(-2)))
        store.save()

        #expect(FilterStore(defaults: defaults, now: now).filter == ExperienceFilter(vibe: .chill))
    }

    @Test func todayIsDroppedOnLoadBecauseSameDayBookingIsNotOffered() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(date: .on(day(0)), partySize: 4)
        store.save()

        #expect(FilterStore(defaults: defaults, now: now).filter == ExperienceFilter(partySize: 4))
    }

    @Test func tomorrowIsKept() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(date: .on(day(1)))
        store.save()

        #expect(FilterStore(defaults: defaults, now: now).filter.date == .on(day(1)))
    }

    @Test func hiddenPresetIsDroppedOnLoad() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(date: .thisWeekend)
        store.save()

        // Loaded again on Sunday, when "This weekend" has no bookable day left.
        #expect(FilterStore(defaults: defaults, now: now.addingTimeInterval(6 * 86_400)).filter.date == nil)
    }

    @Test func decodedPartySizeIsClamped() throws {
        let data = try #require(#"{"swimAbility":"confident","timesOfDay":[],"sort":"recommended","partySize":99}"#.data(using: .utf8))
        defaults.set(data, forKey: FilterStore.storageKey)

        #expect(FilterStore(defaults: defaults, now: now).filter.partySize == 10)
    }

    @Test func corruptDataIsIgnored() throws {
        defaults.set(Data("not json".utf8), forKey: FilterStore.storageKey)
        #expect(FilterStore(defaults: defaults, now: now).filter == ExperienceFilter())

        defaults.set("a string, not data", forKey: FilterStore.storageKey)
        #expect(FilterStore(defaults: defaults, now: now).filter == ExperienceFilter())
    }

    @Test func resetClearsTheSavedFilter() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(budget: .upTo1000)
        store.save()
        #expect(defaults.data(forKey: FilterStore.storageKey) != nil)

        store.reset()
        #expect(store.filter == ExperienceFilter())
        #expect(defaults.data(forKey: FilterStore.storageKey) == nil)
    }

    @Test func savingTheDefaultFilterClearsStorage() {
        let store = FilterStore(defaults: defaults, now: now)
        store.filter = ExperienceFilter(budget: .upTo1000)
        store.save()
        store.filter = ExperienceFilter()
        store.save()

        #expect(defaults.data(forKey: FilterStore.storageKey) == nil)
    }
}
