import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// Filters by feeling, time, budget and people, never by region.
struct FilterSheet: View {
    @Binding var filter: ExperienceFilter
    let experiences: [Experience]
    /// Sold out for the chosen dates, so the count matches the feed.
    let unavailableIDs: Set<String>
    let baseCity: BaseCity
    let language: AppLanguage
    let now: Date

    @Environment(\.dismiss) private var dismiss

    private var resultCount: Int {
        ExperienceSearch.count(
            experiences: experiences,
            filter: filter,
            baseCity: baseCity,
            now: now,
            unavailableIDs: unavailableIDs
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                DateSection(date: $filter.date, confirmedDeparturesOnly: $filter.confirmedDeparturesOnly, language: language, now: now)
                BudgetSection(budget: $filter.budget, language: language)
                PeopleSection(filter: $filter, language: language)
                TimeOfDaySection(filter: $filter, language: language)
                TravelSection(travelLimit: $filter.travelLimit, baseCity: baseCity, language: language)
                WaterSection(filter: $filter, language: language)
                SortSection(sort: $filter.sort, language: language)
            }
            .navigationTitle(L10n.text(.filterTitle, language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.text(.filterReset, language)) {
                        filter = ExperienceFilter()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(L10n.showCount(resultCount, language)) {
                    dismiss()
                }
                .buttonStyle(NLPrimaryButtonStyle(fullWidth: true))
                .padding(.horizontal, NLMetrics.pagePadding)
                .padding(.vertical, 10)
                .background(.regularMaterial)
            }
            .tint(Color.nlTeal)
        }
        .presentationDetents([.medium, .large])
    }
}
