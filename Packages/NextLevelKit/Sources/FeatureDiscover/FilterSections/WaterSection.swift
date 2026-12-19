import SwiftUI
import CoreModels
import AppStrings

/// Vibe, trip length and kind of water.
struct WaterSection: View {
    @Binding var filter: ExperienceFilter
    let language: AppLanguage

    var body: some View {
        Section {
            Picker(L10n.text(.filterVibe, language), selection: $filter.vibe) {
                Text(L10n.text(.filterAny, language)).tag(Vibe?.none)
                ForEach(Vibe.allCases) { vibe in
                    Text(L10n.name(vibe, language)).tag(Vibe?.some(vibe))
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        } header: {
            Text(L10n.text(.filterVibe, language))
        }

        Section {
            Picker(L10n.text(.filterLength, language), selection: $filter.length) {
                Text(L10n.text(.filterAny, language)).tag(TripLength?.none)
                ForEach(TripLength.allCases) { length in
                    Text(L10n.name(length, language)).tag(TripLength?.some(length))
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        } header: {
            Text(L10n.text(.filterLength, language))
        }

        Section {
            Picker(L10n.text(.filterWater, language), selection: $filter.waterType) {
                Text(L10n.text(.filterAny, language)).tag(WaterType?.none)
                ForEach(WaterType.allCases) { water in
                    Text(L10n.name(water, language)).tag(WaterType?.some(water))
                }
            }
        } header: {
            Text(L10n.text(.filterWater, language))
        }
    }
}
