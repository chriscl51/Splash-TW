import Foundation

/// Filters expressed as feelings, time, budget and people, never as regions.
/// Each criterion's check lives in `FilterRule` (see `FilterCriterion`).
public struct ExperienceFilter: Equatable, Codable, Sendable {
    public static let partySizeRange = 1...10

    public var vibe: Vibe?
    public var length: TripLength?
    public var waterType: WaterType?
    /// `.confident` means no restriction.
    public var swimAbility: SwimAbility
    /// Nil means any travel time.
    public var travelLimit: TravelLimit?
    public var date: DateChoice?
    public var budget: BudgetLimit?
    /// Youngest guest in the group.
    public var guestAge: GuestAgeGroup?
    /// 1...10, nil when not set.
    public var partySize: Int? {
        didSet { partySize = Self.clamped(partySize) }
    }
    /// Empty means any time of day.
    public var timesOfDay: Set<TimeOfDay>
    public var confirmedDeparturesOnly: Bool
    public var sort: ExperienceSort

    public init(
        vibe: Vibe? = nil,
        length: TripLength? = nil,
        waterType: WaterType? = nil,
        swimAbility: SwimAbility = .confident,
        travelLimit: TravelLimit? = nil,
        date: DateChoice? = nil,
        budget: BudgetLimit? = nil,
        guestAge: GuestAgeGroup? = nil,
        partySize: Int? = nil,
        timesOfDay: Set<TimeOfDay> = [],
        confirmedDeparturesOnly: Bool = false,
        sort: ExperienceSort = .recommended
    ) {
        self.vibe = vibe
        self.length = length
        self.waterType = waterType
        self.swimAbility = swimAbility
        self.travelLimit = travelLimit
        self.date = date
        self.budget = budget
        self.guestAge = guestAge
        self.partySize = Self.clamped(partySize)
        self.timesOfDay = timesOfDay
        self.confirmedDeparturesOnly = confirmedDeparturesOnly
        self.sort = sort
    }

    // MARK: Matching

    public func matches(_ experience: Experience, baseCity: BaseCity, now: Date = Date()) -> Bool {
        let context = FilterContext(baseCity: baseCity, now: now)
        return activeCriteria.allSatisfy { $0.rule.matches(self, experience, context) }
    }

    public func apply(to experiences: [Experience], baseCity: BaseCity, now: Date = Date()) -> [Experience] {
        experiences.filter { matches($0, baseCity: baseCity, now: now) }
    }

    // MARK: Active criteria

    /// Criteria the visitor has set, in a fixed order. Sort is not a criterion.
    public var activeCriteria: [FilterCriterion] {
        FilterCriterion.allCases.filter { $0.rule.isActive(self) }
    }

    /// Number of active filters, for the badge on the filter button.
    public var activeCount: Int {
        activeCriteria.count
    }

    public func isActive(_ criterion: FilterCriterion) -> Bool {
        criterion.rule.isActive(self)
    }

    /// A copy with one criterion cleared back to its default.
    public func removing(_ criterion: FilterCriterion) -> ExperienceFilter {
        var copy = self
        criterion.rule.clear(&copy)
        return copy
    }

    // MARK: Editing helpers

    public mutating func toggle(_ time: TimeOfDay) {
        if timesOfDay.contains(time) {
            timesOfDay.remove(time)
        } else {
            timesOfDay.insert(time)
        }
    }

    /// Not set → 1 → … → 10.
    public mutating func incrementPartySize() {
        partySize = (partySize ?? 0) + 1
    }

    /// 10 → … → 1 → not set.
    public mutating func decrementPartySize() {
        guard let partySize else { return }
        self.partySize = partySize <= Self.partySizeRange.lowerBound ? nil : partySize - 1
    }

    // MARK: Saved filters

    /// Makes a decoded filter safe to use: decoding skips `didSet`, so party size is
    /// clamped here, then any date choice that no longer covers a bookable day is dropped.
    public func normalized(now: Date, minimumDaysAhead: Int = BookingRules.minimumDaysAhead) -> ExperienceFilter {
        var copy = self
        copy.partySize = Self.clamped(partySize)
        return copy.droppingExpiredDate(now: now, minimumDaysAhead: minimumDaysAhead)
    }

    /// Drops a date choice that no longer covers any bookable day: a picked date
    /// before today + `minimumDaysAhead` (so a saved "today" goes too), or a preset
    /// that is currently hidden, like "This weekend" on a Sunday. Everything else is kept.
    public func droppingExpiredDate(now: Date, minimumDaysAhead: Int = BookingRules.minimumDaysAhead) -> ExperienceFilter {
        guard let date, !date.isOffered(now: now, minimumDaysAhead: minimumDaysAhead) else { return self }
        return removing(.date)
    }

    private static func clamped(_ value: Int?) -> Int? {
        value.map { min(max($0, partySizeRange.lowerBound), partySizeRange.upperBound) }
    }
}

// MARK: Decoding

extension ExperienceFilter {
    /// Filters saved before "confirmed departures only" existed have no such key.
    /// Decode it as `false` instead of failing, so a saved filter isn't silently reset.
    /// Values are assigned directly (no clamping), same as the synthesized decoder;
    /// `normalized(now:)` clamps them afterwards.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        vibe = try c.decodeIfPresent(Vibe.self, forKey: .vibe)
        length = try c.decodeIfPresent(TripLength.self, forKey: .length)
        waterType = try c.decodeIfPresent(WaterType.self, forKey: .waterType)
        swimAbility = try c.decode(SwimAbility.self, forKey: .swimAbility)
        travelLimit = try c.decodeIfPresent(TravelLimit.self, forKey: .travelLimit)
        date = try c.decodeIfPresent(DateChoice.self, forKey: .date)
        budget = try c.decodeIfPresent(BudgetLimit.self, forKey: .budget)
        guestAge = try c.decodeIfPresent(GuestAgeGroup.self, forKey: .guestAge)
        partySize = try c.decodeIfPresent(Int.self, forKey: .partySize)
        timesOfDay = try c.decode(Set<TimeOfDay>.self, forKey: .timesOfDay)
        confirmedDeparturesOnly = try c.decodeIfPresent(Bool.self, forKey: .confirmedDeparturesOnly) ?? false
        sort = try c.decode(ExperienceSort.self, forKey: .sort)
    }
}
