import SwiftUI
import CoreModels
import AppStrings

/// Travel time from the visitor's base city (never a region).
struct TravelSection: View {
    @Binding var travelLimit: TravelLimit?
    let baseCity: BaseCity
    let language: AppLanguage

    var body: some View {
        Section {
            Picker(L10n.text(.filterTravel, language), selection: $travelLimit) {
                Text(L10n.text(.filterAny, language)).tag(TravelLimit?.none)
                ForEach(TravelLimit.allCases) { limit in
                    Text(L10n.name(limit, from: baseCity, language)).tag(TravelLimit?.some(limit))
                }
            }
        } header: {
            Text(L10n.text(.filterTravel, language))
        }
    }
}
