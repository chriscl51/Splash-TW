import Foundation

/// One step of the day, e.g. "08:30 · Meet at the harbour".
public struct ItineraryStep: Hashable, Codable, Sendable {
    public let time: String
    public let text: LocalizedText

    public init(time: String, text: LocalizedText) {
        self.time = time
        self.text = text
    }
}

/// A bookable water experience. Everything the visitor needs to decide is here;
/// the place name (`place`) is supporting detail, not the headline.
public struct Experience: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    /// Headline written as an experience: verb + picture + one unique thing.
    public let title: LocalizedText
    public let tagline: LocalizedText
    public let summary: LocalizedText

    /// Asset names. Photos are added by the team in the app's Assets catalog;
    /// a placeholder is shown until an image with this name exists.
    public let heroImage: String
    public let galleryImages: [String]

    public let vibe: Vibe
    public let length: TripLength
    public let waterType: WaterType
    public let swimLevel: SwimLevel

    /// Travel time in minutes from each base city where the trip makes sense.
    public let travelMinutes: [BaseCity: Int]
    /// Months (1...12) when the experience runs.
    public let bestMonths: Set<Int>
    public let durationHours: Double
    /// Price per person in TWD.
    public let priceFrom: Int
    public let minAge: Int
    public let startTimes: [String]

    public let itinerary: [ItineraryStep]
    public let included: [LocalizedText]
    public let bring: [LocalizedText]
    public let goodFor: [LocalizedText]

    public let place: LocalizedText
    public let regionHint: LocalizedText
    public let meetingPoint: LocalizedText

    /// The fictional sample operator responsible for this experience.
    public let operatorInfo: OperatorInfo?
    public let refundPolicy: RefundPolicy?
    public let weatherPolicy: WeatherPolicy?
    /// Minimum booked guests required for the departure to run.
    public let minGuestsToRun: Int
    /// Added in Stage 3 Part E; nil until a supplied tip applies.
    public let stayTip: StayTip?
    public let reviews: [Review]
    /// Weekday discounts; may be empty.
    public let offers: [Offer]

    /// Prices, times and seats are made-up demo values while true.
    public let isSampleData: Bool

    public init(
        id: String,
        title: LocalizedText,
        tagline: LocalizedText,
        summary: LocalizedText,
        heroImage: String,
        galleryImages: [String],
        vibe: Vibe,
        length: TripLength,
        waterType: WaterType,
        swimLevel: SwimLevel,
        travelMinutes: [BaseCity: Int],
        bestMonths: Set<Int>,
        durationHours: Double,
        priceFrom: Int,
        minAge: Int,
        startTimes: [String],
        itinerary: [ItineraryStep],
        included: [LocalizedText],
        bring: [LocalizedText],
        goodFor: [LocalizedText],
        place: LocalizedText,
        regionHint: LocalizedText,
        meetingPoint: LocalizedText,
        operatorInfo: OperatorInfo? = nil,
        refundPolicy: RefundPolicy? = nil,
        weatherPolicy: WeatherPolicy? = nil,
        minGuestsToRun: Int = 1,
        stayTip: StayTip? = nil,
        reviews: [Review] = [],
        offers: [Offer] = [],
        isSampleData: Bool = true
    ) {
        self.id = id
        self.title = title
        self.tagline = tagline
        self.summary = summary
        self.heroImage = heroImage
        self.galleryImages = galleryImages
        self.vibe = vibe
        self.length = length
        self.waterType = waterType
        self.swimLevel = swimLevel
        self.travelMinutes = travelMinutes
        self.bestMonths = bestMonths
        self.durationHours = durationHours
        self.priceFrom = priceFrom
        self.minAge = minAge
        self.startTimes = startTimes
        self.itinerary = itinerary
        self.included = included
        self.bring = bring
        self.goodFor = goodFor
        self.place = place
        self.regionHint = regionHint
        self.meetingPoint = meetingPoint
        self.operatorInfo = operatorInfo
        self.refundPolicy = refundPolicy
        self.weatherPolicy = weatherPolicy
        self.minGuestsToRun = max(minGuestsToRun, 1)
        self.stayTip = stayTip
        self.reviews = reviews
        self.offers = offers
        self.isSampleData = isSampleData
    }

    public var reviewSummary: ReviewSummary {
        ReviewSummary(reviews: reviews)
    }

    /// Hero first, then the gallery.
    public var allImages: [String] {
        [heroImage] + galleryImages.filter { $0 != heroImage }
    }

    /// Travel time from the visitor's city; if the trip isn't offered from there,
    /// falls back to the closest base city.
    public func travel(from city: BaseCity) -> (city: BaseCity, minutes: Int)? {
        if let minutes = travelMinutes[city] {
            return (city, minutes)
        }
        return travelMinutes
            .min { lhs, rhs in lhs.value < rhs.value }
            .map { ($0.key, $0.value) }
    }

    public func isInSeason(month: Int) -> Bool {
        bestMonths.contains(month)
    }
}
