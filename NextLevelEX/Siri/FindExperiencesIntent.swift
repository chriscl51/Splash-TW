import AppIntents
import AppFeature

// The voice version of "Match my vibe". Siri fills in whatever the visitor said
// (mood, time, water, city, swimming); everything else is optional. The filtering
// and ranking are the same rules the app's screens use (ExperienceFilter + VibeMatcher).

enum MoodOption: String, AppEnum {
    case relaxing, exciting

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Mood")
    static let caseDisplayRepresentations: [MoodOption: DisplayRepresentation] = [
        .relaxing: "Relaxing",
        .exciting: "Exciting"
    ]

    var vibe: Vibe { self == .relaxing ? .chill : .thrill }
}

enum TimeOption: String, AppEnum {
    case halfDay, fullDay

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Time available")
    static let caseDisplayRepresentations: [TimeOption: DisplayRepresentation] = [
        .halfDay: "Half a day",
        .fullDay: "A full day"
    ]

    var length: TripLength { self == .halfDay ? .halfDay : .fullDay }
}

enum WaterOption: String, AppEnum {
    case sea, river, lake, hotSpring

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Kind of water")
    static let caseDisplayRepresentations: [WaterOption: DisplayRepresentation] = [
        .sea: "Sea",
        .river: "River",
        .lake: "Lake",
        .hotSpring: "Hot spring"
    ]

    var waterType: WaterType {
        switch self {
        case .sea: return .sea
        case .river: return .river
        case .lake: return .lake
        case .hotSpring: return .hotSpring
        }
    }
}

enum CityOption: String, AppEnum {
    case taipei, taichung, kaohsiung, hualien

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Starting city")
    static let caseDisplayRepresentations: [CityOption: DisplayRepresentation] = [
        .taipei: "Taipei",
        .taichung: "Taichung",
        .kaohsiung: "Kaohsiung",
        .hualien: "Hualien"
    ]

    var city: BaseCity { BaseCity(rawValue: rawValue) ?? .taipei }
}

struct FindExperiencesIntent: AppIntent {
    static let title: LocalizedStringResource = "Find water experiences"
    static let description = IntentDescription(
        "Suggests up to three water experiences in Taiwan (snorkeling, rafting, kayaking, paddleboarding, surfing, hot springs) that match a mood, the time available, the kind of water, the starting city and swimming ability."
    )

    @Parameter(title: "Mood")
    var mood: MoodOption?

    @Parameter(title: "Time available")
    var time: TimeOption?

    @Parameter(title: "Kind of water")
    var water: WaterOption?

    @Parameter(title: "Starting city")
    var city: CityOption?

    @Parameter(title: "Can swim", default: true)
    var canSwim: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<[ExperienceEntity]> & ProvidesDialog {
        let language = SiriContext.language
        let baseCity = city?.city ?? SiriContext.baseCity
        let all = try await AppServices.live.experiences.allExperiences()

        let filter = ExperienceFilter(
            vibe: mood?.vibe,
            length: time?.length,
            waterType: water?.waterType,
            // "Can't swim" hides everything that needs swimming, exactly as before.
            swimAbility: canSwim ? .confident : .cannotSwim
        )
        let matching = filter.apply(to: all, baseCity: baseCity)

        // Rank with the same weights as the photo quiz; prefer trips offered from the visitor's city.
        var traits: [VibeTrait] = []
        if let water { traits.append(Self.trait(for: water)) }
        if let mood { traits.append(mood == .relaxing ? .calm : .adrenaline) }
        if let time { traits.append(time == .halfDay ? .halfDay : .fullDay) }

        let nearbyFirst = matching.sorted { lhs, rhs in
            (lhs.travelMinutes[baseCity] ?? Int.max) < (rhs.travelMinutes[baseCity] ?? Int.max)
        }
        // Lead with trips that run this month; out-of-season ones only fill remaining spots.
        let thisMonth = [TaipeiTime.calendar.startOfDay(for: Date())]
        let inSeason = nearbyFirst.filter { ExperienceSorter.seasonStatus(for: $0, relevantDays: thisMonth).isInSeason }
        let outOfSeason = nearbyFirst.filter { !ExperienceSorter.seasonStatus(for: $0, relevantDays: thisMonth).isInSeason }
        let picks = Array(
            (VibeMatcher.recommend(from: inSeason, traits: traits, limit: 3)
                + VibeMatcher.recommend(from: outOfSeason, traits: traits, limit: 3))
                .prefix(3)
        )
        let entities = picks.map { ExperienceEntity(experience: $0, language: language, baseCity: baseCity) }

        let dialog = entities.isEmpty
            ? SiriText.noMatch(language)
            : SiriText.found(entities.count, language)
        return .result(value: entities, dialog: "\(dialog)")
    }

    private static func trait(for water: WaterOption) -> VibeTrait {
        switch water {
        case .sea: return .sea
        case .river: return .river
        case .lake: return .lake
        case .hotSpring: return .hotSpring
        }
    }
}
