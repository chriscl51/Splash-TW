import CoreSpotlight
import AppFeature

/// Puts every experience into Spotlight's semantic index, which Siri AI also reads.
/// Indexing the same id again updates the entry, so running this at every launch is safe.
@available(iOS 18.0, *)
enum ExperienceSpotlightIndexer {
    static let indexName = "NextLevelEX_Experiences"

    static func indexAll() async {
        do {
            let experiences = try await AppServices.live.experiences.allExperiences()
            let entities = experiences.map(SiriContext.entity)
            // One index instance used within this single task, as Core Spotlight requires.
            try await CSSearchableIndex(name: indexName).indexAppEntities(entities)
        } catch {
            // Spotlight is a nice-to-have; the app keeps working if indexing fails.
        }
    }
}
