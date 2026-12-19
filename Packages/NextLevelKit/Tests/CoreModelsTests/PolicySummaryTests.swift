import Testing
@testable import CoreModels

@Suite("PolicySummary")
struct PolicySummaryTests {
    private let text = LocalizedText(en: "Weather", zh: "天氣", ja: "天気", ko: "날씨")

    @Test func freeCancellationDeadlineUsesTheHighestFreeTier() {
        let experience = Fixture.experience(id: "policy", startTimes: ["09:00"])
        let policy = RefundPolicy(tiers: [RefundTier(daysBefore: 3, refundPercent: 100), RefundTier(daysBefore: 1, refundPercent: 50)])
        let withPolicy = Experience(
            id: experience.id, title: experience.title, tagline: experience.tagline, summary: experience.summary,
            heroImage: experience.heroImage, galleryImages: experience.galleryImages, vibe: experience.vibe,
            length: experience.length, waterType: experience.waterType, swimLevel: experience.swimLevel,
            travelMinutes: experience.travelMinutes, bestMonths: experience.bestMonths, durationHours: experience.durationHours,
            priceFrom: experience.priceFrom, minAge: experience.minAge, startTimes: experience.startTimes,
            itinerary: experience.itinerary, included: experience.included, bring: experience.bring, goodFor: experience.goodFor,
            place: experience.place, regionHint: experience.regionHint, meetingPoint: experience.meetingPoint,
            refundPolicy: policy
        )
        let summary = PolicySummary.make(for: withPolicy, day: Fixture.day(2026, 12, 10), now: Fixture.day(2026, 12, 1))
        #expect(summary.freeCancellationUntil == Fixture.day(2026, 12, 7))
    }

    @Test func missingOrNonFreePoliciesHaveNoDeadline() {
        let noPolicy = Fixture.experience(id: "none")
        #expect(PolicySummary.make(for: noPolicy, day: Fixture.day(2026, 12, 10), now: Fixture.now).freeCancellationUntil == nil)

        let noFreePolicy = RefundPolicy(tiers: [RefundTier(daysBefore: 0, refundPercent: 50)])
        let weather = WeatherPolicy(decisionMaker: text, note: text)
        let experience = Experience(
            id: "no-free", title: text, tagline: text, summary: text, heroImage: "h", galleryImages: [],
            vibe: .chill, length: .halfDay, waterType: .sea, swimLevel: .none,
            travelMinutes: [:], bestMonths: [], durationHours: 1, priceFrom: 1, minAge: 0, startTimes: [],
            itinerary: [], included: [], bring: [], goodFor: [], place: text, regionHint: text, meetingPoint: text,
            refundPolicy: noFreePolicy, weatherPolicy: weather
        )
        let summary = PolicySummary.make(for: experience, day: Fixture.day(2026, 12, 10), now: Fixture.now)
        #expect(summary.freeCancellationUntil == nil)
        #expect(summary.weatherNote == text)
    }
}
