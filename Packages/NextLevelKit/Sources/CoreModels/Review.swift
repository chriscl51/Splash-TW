import Foundation

/// A visitor review of an experience. Sample reviews are clearly marked.
public struct Review: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let experienceID: String
    /// First name + initial, e.g. "Mia K."
    public let displayName: String
    /// ISO 3166-1 alpha-2 country code, e.g. "JP".
    public let countryCode: String
    /// 1...5 stars.
    public let rating: Int
    /// Written in the reviewer's own language.
    public let text: String
    public let language: AppLanguage
    /// Taipei day the reviewer took the trip.
    public let tripDate: Date
    /// Asset names. Empty slots until the team adds photos to the Assets catalog.
    public let photoNames: [String]
    public let isVerifiedBooking: Bool
    public let isSampleData: Bool

    public init(
        id: String,
        experienceID: String,
        displayName: String,
        countryCode: String,
        rating: Int,
        text: String,
        language: AppLanguage,
        tripDate: Date,
        photoNames: [String] = [],
        isVerifiedBooking: Bool = true,
        isSampleData: Bool = true
    ) {
        self.id = id
        self.experienceID = experienceID
        self.displayName = displayName
        self.countryCode = countryCode
        self.rating = min(max(rating, 1), 5)
        self.text = text
        self.language = language
        self.tripDate = tripDate
        self.photoNames = photoNames
        self.isVerifiedBooking = isVerifiedBooking
        self.isSampleData = isSampleData
    }
}

/// Count and average of an experience's reviews. Cards hide the rating until there are
/// enough reviews, so one or two opinions can't make a trip look perfect or terrible.
public struct ReviewSummary: Hashable, Sendable {
    public static let minimumReviewsToShowRating = 5

    public let count: Int
    /// nil when there are no reviews.
    public let averageRating: Double?

    public init(reviews: [Review]) {
        count = reviews.count
        averageRating = reviews.isEmpty
            ? nil
            : Double(reviews.map(\.rating).reduce(0, +)) / Double(reviews.count)
    }

    public var showsRatingOnCard: Bool {
        count >= Self.minimumReviewsToShowRating
    }
}
