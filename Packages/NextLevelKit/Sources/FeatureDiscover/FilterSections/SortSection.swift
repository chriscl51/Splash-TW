import SwiftUI
import CoreModels
import AppStrings

struct SortSection: View {
    @Binding var sort: ExperienceSort
    let language: AppLanguage

    var body: some View {
        Section {
            Picker(L10n.text(.filterSort, language), selection: $sort) {
                ForEach(ExperienceSort.allCases) { sort in
                    Text(L10n.name(sort, language)).tag(sort)
                }
            }
        } header: {
            Text(L10n.text(.filterSort, language))
        }
    }
}
