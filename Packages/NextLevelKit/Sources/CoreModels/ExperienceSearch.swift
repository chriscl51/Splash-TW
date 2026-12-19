import Foundation

/// The single entry point screens use to turn the catalogue and a filter into a feed.
/// The same relevant days drive filtering, sorting and the card's season status,
/// so the "Opens in" chip and the order always agree.
public enum ExperienceSearch {
    /// The chosen date's days, or today (its month) when no date is chosen.
    public static func relevantDays(for filter: ExperienceFilter, now: Date) -> [Date] {
        filter.date?.resolvedDays(now: now) ?? [TaipeiTime.calendar.startOfDay(for: now)]
    }

    /// Filter, then sort.
    /// - Parameter unavailableIDs: Experiences whose availability has loaded and has no
    ///   departure with enough seats. They are hidden only while a date is chosen;
    ///   anything still loading stays visible.
    public static func results(
        experiences: [Experience],
        filter: ExperienceFilter,
        baseCity: BaseCity,
        now: Date,
        nextAvailable: [String: Date] = [:],
        unavailableIDs: Set<String> = [],
        unconfirmedIDs: Set<String> = []
    ) -> [Experience] {
        ExperienceSorter.sort(
            matching(experiences: experiences, filter: filter, baseCity: baseCity, now: now, unavailableIDs: unavailableIDs, unconfirmedIDs: unconfirmedIDs),
            by: filter.sort,
            baseCity: baseCity,
            now: now,
            relevantDays: relevantDays(for: filter, now: now),
            nextAvailable: nextAvailable
        )
    }

    /// How many experiences the filter lets through (for "Show N experiences").
    public static func count(
        experiences: [Experience],
        filter: ExperienceFilter,
        baseCity: BaseCity,
        now: Date,
        unavailableIDs: Set<String> = []
    ) -> Int {
        matching(experiences: experiences, filter: filter, baseCity: baseCity, now: now, unavailableIDs: unavailableIDs).count
    }

    public static func seasonStatus(for experience: Experience, filter: ExperienceFilter, now: Date) -> SeasonStatus {
        ExperienceSorter.seasonStatus(for: experience, relevantDays: relevantDays(for: filter, now: now))
    }

    /// What to suggest removing when nothing matches. Removing the date also lifts
    /// the sold-out hiding, since that only applies to chosen dates.
    public static func suggestion(
        experiences: [Experience],
        filter: ExperienceFilter,
        baseCity: BaseCity,
        now: Date,
        unavailableIDs: Set<String> = []
    ) -> FilterRelaxation.Suggestion? {
        FilterRelaxation.suggestion(filter: filter) { candidate in
            count(experiences: experiences, filter: candidate, baseCity: baseCity, now: now, unavailableIDs: unavailableIDs)
        }
    }

    private static func matching(
        experiences: [Experience],
        filter: ExperienceFilter,
        baseCity: BaseCity,
        now: Date,
        unavailableIDs: Set<String>,
        unconfirmedIDs: Set<String> = []
    ) -> [Experience] {
        let matches = filter.apply(to: experiences, baseCity: baseCity, now: now)
        let available = filter.date != nil ? matches.filter { !unavailableIDs.contains($0.id) } : matches
        guard filter.confirmedDeparturesOnly else { return available }
        return available.filter { !unconfirmedIDs.contains($0.id) }
    }
}
