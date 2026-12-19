import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// One-tap filters under the Discover header: date, budget, people and sort.
struct QuickFilterBar: View {
    @Binding var filter: ExperienceFilter
    let language: AppLanguage
    let now: Date
    let onPickDate: @MainActor () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                dateMenu
                budgetMenu
                peopleMenu
                sortMenu
            }
            .padding(.horizontal, NLMetrics.pagePadding)
        }
    }

    // MARK: Menus

    private var dateMenu: some View {
        Menu {
            option(L10n.text(.filterAny, language), isSelected: filter.date == nil) { filter.date = nil }
            ForEach(DateChoice.availableOptions(now: now), id: \.self) { choice in
                option(L10n.name(choice, language), isSelected: filter.date == choice) { filter.date = choice }
            }
            Button(L10n.text(.datePick, language) + "…", systemImage: "calendar") { onPickDate() }
        } label: {
            QuickFilterChip(
                title: filter.date.map { L10n.name($0, language) } ?? L10n.text(.filterDate, language),
                systemImage: "calendar",
                isActive: filter.date != nil
            )
        }
    }

    private var budgetMenu: some View {
        Menu {
            option(L10n.text(.filterAny, language), isSelected: filter.budget == nil) { filter.budget = nil }
            ForEach(BudgetLimit.allCases) { budget in
                option(L10n.name(budget, language), isSelected: filter.budget == budget) { filter.budget = budget }
            }
        } label: {
            QuickFilterChip(
                title: filter.budget.map { L10n.name($0, language) } ?? L10n.text(.filterBudget, language),
                systemImage: "tag",
                isActive: filter.budget != nil
            )
        }
    }

    private var peopleMenu: some View {
        Menu {
            Menu(L10n.text(.filterPartySize, language)) {
                option(L10n.text(.filterAny, language), isSelected: filter.partySize == nil) { filter.partySize = nil }
                ForEach(Array(ExperienceFilter.partySizeRange), id: \.self) { count in
                    option(L10n.partyCount(count, language), isSelected: filter.partySize == count) { filter.partySize = count }
                }
            }
            Menu(L10n.text(.filterKids, language)) {
                option(L10n.text(.filterAny, language), isSelected: filter.guestAge == nil) { filter.guestAge = nil }
                ForEach(GuestAgeGroup.allCases) { age in
                    option(L10n.name(age, language), isSelected: filter.guestAge == age) { filter.guestAge = age }
                }
            }
        } label: {
            QuickFilterChip(
                title: peopleTitle,
                systemImage: "person.2",
                isActive: filter.partySize != nil || filter.guestAge != nil
            )
        }
    }

    private var sortMenu: some View {
        // "Recommended" is the sort's "Any": it is the default order.
        Menu {
            ForEach(ExperienceSort.allCases) { sort in
                option(L10n.name(sort, language), isSelected: filter.sort == sort) { filter.sort = sort }
            }
        } label: {
            QuickFilterChip(
                title: filter.sort == .recommended ? L10n.text(.filterSort, language) : L10n.name(filter.sort, language),
                systemImage: "arrow.up.arrow.down",
                isActive: filter.sort != .recommended
            )
        }
    }

    // MARK: Helpers

    private var peopleTitle: String {
        let parts = [
            filter.partySize.map { L10n.partyCount($0, language) },
            filter.guestAge.map { L10n.name($0, language) }
        ].compactMap { $0 }
        return parts.isEmpty ? L10n.text(.filterPeople, language) : parts.joined(separator: " · ")
    }

    private func option(_ title: String, isSelected: Bool, action: @escaping @MainActor () -> Void) -> some View {
        Button {
            action()
        } label: {
            if isSelected {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
}

/// Capsule on the photo feed; highlighted in the accent colour while active.
private struct QuickFilterChip: View {
    let title: String
    let systemImage: String
    let isActive: Bool

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemImage)
            Text(title)
            Image(systemName: "chevron.down")
                .font(.caption2.weight(.bold))
        }
        .font(.subheadline.weight(.semibold))
        .lineLimit(1)
        .foregroundStyle(isActive ? Color.nlDeep : Color.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background {
            if isActive {
                Capsule().fill(Color.nlSun)
            } else {
                Capsule().fill(.ultraThinMaterial)
            }
        }
        .environment(\.colorScheme, .dark)
    }
}
