import SwiftUI
import CoreModels
import AppStrings

/// Party size, the youngest guest and swimming ability.
struct PeopleSection: View {
    @Binding var filter: ExperienceFilter
    let language: AppLanguage

    var body: some View {
        Section {
            Stepper {
                LabeledContent(
                    L10n.text(.filterPartySize, language),
                    value: filter.partySize.map { L10n.partyCount($0, language) } ?? L10n.text(.filterAny, language)
                )
            } onIncrement: {
                filter.incrementPartySize()
            } onDecrement: {
                filter.decrementPartySize()
            }

            Picker(L10n.text(.filterKids, language), selection: $filter.guestAge) {
                Text(L10n.text(.filterAny, language)).tag(GuestAgeGroup?.none)
                ForEach(GuestAgeGroup.allCases) { age in
                    Text(L10n.name(age, language)).tag(GuestAgeGroup?.some(age))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text(.filterSwim, language))
                Picker(L10n.text(.filterSwim, language), selection: $filter.swimAbility) {
                    ForEach(SwimAbility.allCases) { swim in
                        Text(L10n.name(swim, language)).tag(swim)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        } header: {
            Text(L10n.text(.filterPeople, language))
        }
    }
}
