import AppIntents
import CoreSpotlight
import AppFeature

/// A water experience as Siri and Spotlight see it: photo, headline, tagline,
/// travel time and price. Text follows the device language (Siri's language),
/// not the in-app language picker.
struct ExperienceEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Water experience")
    static let defaultQuery = ExperienceEntityQuery()

    let id: String
    let title: String
    let tagline: String
    let summary: String
    let imageName: String
    let travelText: String?
    let priceText: String
    let keywords: [String]

    init(experience: Experience, language: AppLanguage, baseCity: BaseCity) {
        id = experience.id
        title = experience.title[language]
        tagline = experience.tagline[language]
        summary = experience.summary[language]
        imageName = experience.heroImage
        travelText = experience.travel(from: baseCity).map {
            L10n.travel(from: $0.city, minutes: $0.minutes, language)
        }
        priceText = L10n.priceFrom(experience.priceFrom, language)
        keywords = [
            L10n.name(experience.vibe, language),
            L10n.name(experience.length, language),
            L10n.name(experience.waterType, language),
            experience.place[language]
        ]
    }

    var displayRepresentation: DisplayRepresentation {
        let details = [travelText, priceText].compactMap { $0 }.joined(separator: " · ")
        return DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(tagline)\n\(details)",
            image: DisplayRepresentation.Image(named: imageName)
        )
    }
}

/// Spotlight indexing (iOS 18+). On iOS 17 the app works normally, just without this.
@available(iOS 18.0, *)
extension ExperienceEntity: IndexedEntity {
    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = CSSearchableItemAttributeSet()
        attributes.contentDescription = summary
        attributes.keywords = keywords
        return attributes
    }
}

/// Settings Siri needs outside the app's screens.
enum SiriContext {
    /// Siri speaks the device language, so its answers use that too.
    static var language: AppLanguage { AppLanguage.systemDefault }

    /// The city chosen in the Profile tab (same storage key as AppRootView).
    static var baseCity: BaseCity {
        UserDefaults.standard.string(forKey: "nl.baseCity").flatMap(BaseCity.init(rawValue:)) ?? .taipei
    }

    static func entity(_ experience: Experience) -> ExperienceEntity {
        ExperienceEntity(experience: experience, language: language, baseCity: baseCity)
    }
}

struct ExperienceEntityQuery: EntityStringQuery {
    func entities(for identifiers: [ExperienceEntity.ID]) async throws -> [ExperienceEntity] {
        let all = try await AppServices.live.experiences.allExperiences()
        return all.filter { identifiers.contains($0.id) }.map(SiriContext.entity)
    }

    func entities(matching string: String) async throws -> [ExperienceEntity] {
        let query = string.lowercased()
        let all = try await AppServices.live.experiences.allExperiences()
        return all
            .map(SiriContext.entity)
            .filter { entity in
                ([entity.title, entity.tagline, entity.summary] + entity.keywords)
                    .contains { $0.lowercased().contains(query) }
            }
    }

    func suggestedEntities() async throws -> [ExperienceEntity] {
        try await AppServices.live.experiences.allExperiences().map(SiriContext.entity)
    }
}
