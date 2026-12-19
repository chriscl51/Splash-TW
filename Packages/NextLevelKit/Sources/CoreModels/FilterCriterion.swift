import Foundation

/// One thing the visitor can filter by. Each criterion owns a small `FilterRule`;
/// adding a filter means adding a case and its rule, nothing else.
public enum FilterCriterion: String, CaseIterable, Identifiable, Codable, Sendable {
    case date
    case confirmedDepartures
    case budget
    case guestAge
    case partySize
    case timesOfDay
    case travel
    case swim
    case vibe
    case length
    case waterType

    public var id: String { rawValue }

    var rule: FilterRule {
        switch self {
        case .date: return .date
        case .confirmedDepartures: return .confirmedDepartures
        case .budget: return .budget
        case .guestAge: return .guestAge
        case .partySize: return .partySize
        case .timesOfDay: return .timesOfDay
        case .travel: return .travel
        case .swim: return .swim
        case .vibe: return .vibe
        case .length: return .length
        case .waterType: return .waterType
        }
    }
}

/// What a rule needs besides the filter and the experience.
struct FilterContext: Sendable {
    let baseCity: BaseCity
    let now: Date
}

/// Whether a criterion is set, whether an experience passes it, and how to clear it.
/// `matches` is only asked when `isActive` is true.
struct FilterRule: Sendable {
    let isActive: @Sendable (ExperienceFilter) -> Bool
    let matches: @Sendable (ExperienceFilter, Experience, FilterContext) -> Bool
    let clear: @Sendable (inout ExperienceFilter) -> Void
}

extension FilterRule {
    static let date = FilterRule(
        isActive: { $0.date != nil },
        matches: { filter, experience, context in
            guard let date = filter.date else { return true }
            return experience.isAvailable(onAnyOf: date.resolvedDays(now: context.now))
        },
        clear: { $0.date = nil }
    )

    static let confirmedDepartures = FilterRule(
        isActive: { $0.confirmedDeparturesOnly },
        matches: { _, _, _ in true },
        clear: { $0.confirmedDeparturesOnly = false }
    )

    static let budget = FilterRule(
        isActive: { $0.budget != nil },
        matches: { filter, experience, _ in
            experience.priceFrom <= (filter.budget?.maxPrice ?? .max)
        },
        clear: { $0.budget = nil }
    )

    static let guestAge = FilterRule(
        isActive: { $0.guestAge != nil },
        matches: { filter, experience, _ in
            filter.guestAge?.allows(minAge: experience.minAge) ?? true
        },
        clear: { $0.guestAge = nil }
    )

    /// Counts as a choice, but doesn't hide anything yet: party size is used for
    /// seat availability and booking prefill.
    static let partySize = FilterRule(
        isActive: { $0.partySize != nil },
        matches: { _, _, _ in true },
        clear: { $0.partySize = nil }
    )

    static let timesOfDay = FilterRule(
        isActive: { !$0.timesOfDay.isEmpty },
        matches: { filter, experience, _ in
            !experience.timesOfDay.isDisjoint(with: filter.timesOfDay)
        },
        clear: { $0.timesOfDay = [] }
    )

    /// Uses the exact base city: trips not offered from there are hidden.
    static let travel = FilterRule(
        isActive: { $0.travelLimit != nil },
        matches: { filter, experience, context in
            guard let limit = filter.travelLimit else { return true }
            guard let minutes = experience.travelMinutes[context.baseCity] else { return false }
            return minutes <= limit.minutes
        },
        clear: { $0.travelLimit = nil }
    )

    static let swim = FilterRule(
        isActive: { $0.swimAbility != .confident },
        matches: { filter, experience, _ in
            filter.swimAbility.allows(experience.swimLevel)
        },
        clear: { $0.swimAbility = .confident }
    )

    static let vibe = FilterRule(
        isActive: { $0.vibe != nil },
        matches: { filter, experience, _ in experience.vibe == filter.vibe },
        clear: { $0.vibe = nil }
    )

    static let length = FilterRule(
        isActive: { $0.length != nil },
        matches: { filter, experience, _ in experience.length == filter.length },
        clear: { $0.length = nil }
    )

    static let waterType = FilterRule(
        isActive: { $0.waterType != nil },
        matches: { filter, experience, _ in experience.waterType == filter.waterType },
        clear: { $0.waterType = nil }
    )
}
