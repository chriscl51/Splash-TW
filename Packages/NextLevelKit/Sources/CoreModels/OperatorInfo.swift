import Foundation

/// Fictional operator details shown before booking. Sample values are clearly marked.
public struct OperatorInfo: Hashable, Codable, Sendable {
    public let name: LocalizedText
    public let registrationNumber: String
    public let insurance: InsuranceInfo?
    public let certificationNote: LocalizedText?
    public let contactPhone: String?
    public let contactLineOrEmail: String?
    public let isSampleData: Bool

    public init(
        name: LocalizedText,
        registrationNumber: String,
        insurance: InsuranceInfo? = nil,
        certificationNote: LocalizedText? = nil,
        contactPhone: String? = nil,
        contactLineOrEmail: String? = nil,
        isSampleData: Bool = true
    ) {
        self.name = name
        self.registrationNumber = registrationNumber
        self.insurance = insurance
        self.certificationNote = certificationNote
        self.contactPhone = contactPhone
        self.contactLineOrEmail = contactLineOrEmail
        self.isSampleData = isSampleData
    }
}

/// Insurance details supplied by an operator.
public struct InsuranceInfo: Hashable, Codable, Sendable {
    public let insurer: LocalizedText
    public let validUntil: Date

    public init(insurer: LocalizedText, validUntil: Date) {
        self.insurer = insurer
        self.validUntil = validUntil
    }
}

/// A cancellation tier applied when a visitor cancels this many Taipei calendar days before departure.
public struct RefundTier: Hashable, Codable, Sendable {
    public let daysBefore: Int
    public let refundPercent: Int

    public init(daysBefore: Int, refundPercent: Int) {
        self.daysBefore = max(daysBefore, 0)
        self.refundPercent = min(max(refundPercent, 0), 100)
    }
}

/// Cancellation terms for a specific experience.
public struct RefundPolicy: Hashable, Codable, Sendable {
    public let tiers: [RefundTier]
    public let isSampleData: Bool

    public init(tiers: [RefundTier], isSampleData: Bool = true) {
        self.tiers = tiers.sorted { $0.daysBefore > $1.daysBefore }
        self.isSampleData = isSampleData
    }

    /// Refund percentage based on Taipei calendar days before the experience day.
    public func refundPercent(
        bookingDay: Date,
        cancelAt: Date,
        operatorCancelled: Bool = false
    ) -> Int {
        if operatorCancelled { return 100 }

        let calendar = TaipeiTime.calendar
        let cancellationDay = calendar.startOfDay(for: cancelAt)
        let departureDay = calendar.startOfDay(for: bookingDay)
        let daysBefore = max(
            calendar.dateComponents([.day], from: cancellationDay, to: departureDay).day ?? 0,
            0
        )

        return tiers.first(where: { daysBefore >= $0.daysBefore })?.refundPercent ?? 0
    }
}

public enum WeatherPolicyOption: String, CaseIterable, Codable, Sendable {
    case fullRefund
    case freeReschedule
}

/// Safety and weather terms for a specific experience.
public struct WeatherPolicy: Hashable, Codable, Sendable {
    public let decisionMaker: LocalizedText
    public let noticeHoursBefore: Int?
    public let options: Set<WeatherPolicyOption>
    public let note: LocalizedText
    public let isSampleData: Bool

    public init(
        decisionMaker: LocalizedText,
        noticeHoursBefore: Int? = nil,
        options: Set<WeatherPolicyOption> = [],
        note: LocalizedText,
        isSampleData: Bool = true
    ) {
        self.decisionMaker = decisionMaker
        self.noticeHoursBefore = noticeHoursBefore
        self.options = options
        self.note = note
        self.isSampleData = isSampleData
    }
}
