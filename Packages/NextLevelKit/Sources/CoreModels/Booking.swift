import Foundation

/// One departure of an experience on one day.
public struct Slot: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let experienceID: String
    /// Start of the day in Asia/Taipei.
    public let day: Date
    /// "HH:mm"
    public let startTime: String
    public let capacity: Int
    public let remaining: Int

    public init(experienceID: String, day: Date, startTime: String, capacity: Int, remaining: Int) {
        self.experienceID = experienceID
        self.day = day
        self.startTime = startTime
        self.capacity = capacity
        self.remaining = remaining
        self.id = "\(experienceID)|\(Int(day.timeIntervalSince1970))|\(startTime)"
    }

    public var isSoldOut: Bool { remaining <= 0 }

    public var startDate: Date { TaipeiTime.date(on: day, at: startTime) }
}

public struct PaymentReceipt: Hashable, Codable, Sendable {
    public let reference: String
    public let amount: Int
    public let paidAt: Date
    /// True for the demo payment service: no money moved.
    public let isDemo: Bool

    public init(reference: String, amount: Int, paidAt: Date, isDemo: Bool) {
        self.reference = reference
        self.amount = amount
        self.paidAt = paidAt
        self.isDemo = isDemo
    }
}

public enum BookingStatus: String, Codable, Sendable {
    case confirmed
    case cancelled
}

/// A confirmed purchase. It copies what the trip screen needs so it still
/// works if the experience later changes or disappears from the catalogue.
public struct Booking: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let experienceID: String
    public let title: LocalizedText
    public let heroImage: String
    public var day: Date
    public var startTime: String
    public let guests: Int
    public let totalPrice: Int
    public let meetingPoint: LocalizedText
    public let bring: [LocalizedText]
    public var status: BookingStatus
    public let createdAt: Date
    public let ticketCode: String
    public let paymentReference: String
    public let isDemo: Bool
    /// Policy facts calculated for this departure at checkout time.
    public let policySummary: PolicySummary?

    public init(
        id: UUID = UUID(),
        experienceID: String,
        title: LocalizedText,
        heroImage: String,
        day: Date,
        startTime: String,
        guests: Int,
        totalPrice: Int,
        meetingPoint: LocalizedText,
        bring: [LocalizedText],
        status: BookingStatus = .confirmed,
        createdAt: Date = Date(),
        ticketCode: String,
        paymentReference: String,
        isDemo: Bool,
        policySummary: PolicySummary? = nil
    ) {
        self.id = id
        self.experienceID = experienceID
        self.title = title
        self.heroImage = heroImage
        self.day = day
        self.startTime = startTime
        self.guests = guests
        self.totalPrice = totalPrice
        self.meetingPoint = meetingPoint
        self.bring = bring
        self.status = status
        self.createdAt = createdAt
        self.ticketCode = ticketCode
        self.paymentReference = paymentReference
        self.isDemo = isDemo
        self.policySummary = policySummary
    }

    public static func make(experience: Experience, slot: Slot, guests: Int, receipt: PaymentReceipt) -> Booking {
        Booking(
            experienceID: experience.id,
            title: experience.title,
            heroImage: experience.heroImage,
            day: slot.day,
            startTime: slot.startTime,
            guests: guests,
            totalPrice: receipt.amount,
            meetingPoint: experience.meetingPoint,
            bring: experience.bring,
            ticketCode: makeTicketCode(),
            paymentReference: receipt.reference,
            isDemo: receipt.isDemo,
            policySummary: PolicySummary.make(for: experience, day: slot.day, now: receipt.paidAt)
        )
    }

    public var startDate: Date { TaipeiTime.date(on: day, at: startTime) }

    public func isUpcoming(now: Date = Date()) -> Bool {
        status == .confirmed && startDate >= TaipeiTime.calendar.startOfDay(for: now)
    }

    /// "NLX-7K3Q9P": short, readable, no 0/O or 1/I confusion.
    public static func makeTicketCode() -> String {
        let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        let body = (0..<6).map { _ in String(alphabet.randomElement() ?? "X") }.joined()
        return "NLX-" + body
    }
}
