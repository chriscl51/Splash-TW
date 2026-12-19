import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// Multi-select: none selected means any time.
struct TimeOfDaySection: View {
    @Binding var filter: ExperienceFilter
    let language: AppLanguage

    var body: some View {
        Section {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(TimeOfDay.allCases) { time in
                    let isOn = filter.timesOfDay.contains(time)
                    Button {
                        filter.toggle(time)
                    } label: {
                        Text(L10n.name(time, language))
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .foregroundStyle(isOn ? Color.white : Color.nlDeep)
                            .background(isOn ? Color.nlTeal : Color.nlOcean.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text(L10n.text(.filterTimeOfDay, language))
        }
    }
}
