import Foundation

/// When nothing matches, finds the one filter whose removal brings back the most results.
public enum FilterRelaxation {
    public struct Suggestion: Equatable, Sendable {
        public let criterion: FilterCriterion
        public let resultCount: Int

        public init(criterion: FilterCriterion, resultCount: Int) {
            self.criterion = criterion
            self.resultCount = resultCount
        }
    }

    /// Nil when the filter already has results or no single removal helps.
    /// Ties go to the criterion listed first in `FilterCriterion`.
    public static func suggestion(
        filter: ExperienceFilter,
        experiences: [Experience],
        baseCity: BaseCity,
        now: Date
    ) -> Suggestion? {
        suggestion(filter: filter) { candidate in
            candidate.apply(to: experiences, baseCity: baseCity, now: now).count
        }
    }

    /// Same, with a caller-supplied result count (e.g. one that also hides sold-out trips).
    public static func suggestion(filter: ExperienceFilter, count: (ExperienceFilter) -> Int) -> Suggestion? {
        guard count(filter) == 0 else { return nil }

        var best: Suggestion?
        for criterion in filter.activeCriteria {
            let resultCount = count(filter.removing(criterion))
            if resultCount > (best?.resultCount ?? 0) {
                best = Suggestion(criterion: criterion, resultCount: resultCount)
            }
        }
        return best
    }
}
