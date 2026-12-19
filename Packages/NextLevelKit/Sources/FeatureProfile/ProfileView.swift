import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// Language and home city. Both are stored by the app shell and passed in as bindings.
public struct ProfileView: View {
    @Binding private var language: AppLanguage
    @Binding private var baseCity: BaseCity
    private let seasonalIcons: Binding<Bool>?

    public init(language: Binding<AppLanguage>, baseCity: Binding<BaseCity>, seasonalIcons: Binding<Bool>? = nil) {
        _language = language
        _baseCity = baseCity
        self.seasonalIcons = seasonalIcons
    }

    public var body: some View {
        Form {
            Section {
                Picker(L10n.text(.profileLanguage, language), selection: $language) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            } header: {
                Text(L10n.text(.profileLanguage, language))
            }

            Section {
                Picker(L10n.text(.profileBaseCity, language), selection: $baseCity) {
                    ForEach(BaseCity.allCases) { city in
                        Text(L10n.name(city, language)).tag(city)
                    }
                }
            } header: {
                Text(L10n.text(.profileBaseCity, language))
            } footer: {
                Text(L10n.text(.profileBaseCityNote, language))
            }

            if let seasonalIcons {
                Section {
                    Toggle(L10n.text(.profileSeasonalIcon, language), isOn: seasonalIcons)
                } footer: {
                    Text(L10n.text(.profileSeasonalIconNote, language))
                }
            }

            Section {
                Text(L10n.text(.profileSampleNote, language))
                    .font(.footnote)
                    .foregroundStyle(Color.nlMuted)
                LabeledContent(L10n.text(.profileVersion, language), value: Self.versionText)
            } header: {
                Text(L10n.text(.profileAbout, language))
            }
        }
        // Regular days keep the standard grouped background; Christmas shows the snow behind.
        .scrollContentBackground(NLSeason.isChristmas ? .hidden : .automatic)
        .background(NLPageBackground())
        .navigationTitle(L10n.text(.profileTitle, language))
        .tint(Color.nlTeal)
    }

    private static var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "0.1"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
