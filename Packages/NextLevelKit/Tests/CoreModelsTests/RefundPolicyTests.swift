import Foundation
import Testing
@testable import CoreModels

@Suite("RefundPolicy")
struct RefundPolicyTests {
    private let policy = RefundPolicy(tiers: [
        RefundTier(daysBefore: 3, refundPercent: 100),
        RefundTier(daysBefore: 1, refundPercent: 50),
        RefundTier(daysBefore: 0, refundPercent: 0)
    ])

    private let departureDay = Fixture.day(2026, 12, 10)

    @Test func refundTiersUseTaipeiCalendarDayBoundaries() {
        #expect(policy.refundPercent(bookingDay: departureDay, cancelAt: Fixture.date(2026, 12, 7, hour: 23)) == 100)
        #expect(policy.refundPercent(bookingDay: departureDay, cancelAt: Fixture.date(2026, 12, 8, hour: 0)) == 50)
        #expect(policy.refundPercent(bookingDay: departureDay, cancelAt: Fixture.date(2026, 12, 9, hour: 23)) == 50)
        #expect(policy.refundPercent(bookingDay: departureDay, cancelAt: Fixture.date(2026, 12, 10, hour: 0)) == 0)
    }

    @Test func operatorCancellationAlwaysRefundsInFull() {
        #expect(
            policy.refundPercent(
                bookingDay: departureDay,
                cancelAt: Fixture.date(2026, 12, 10, hour: 12),
                operatorCancelled: true
            ) == 100
        )
    }
}
