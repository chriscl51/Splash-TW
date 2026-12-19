import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

struct BookingPolicySummary: View {
    let summary: PolicySummary
    let language: AppLanguage
    @State private var isShowingDetails = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let deadline = summary.freeCancellationUntil {
                Label(
                    L10n.format(.policyFreeCancellationUntil, language, L10n.date(deadline, template: "yMMMd", language)),
                    systemImage: "calendar.badge.checkmark"
                )
            }
            if let weatherNote = summary.weatherNote {
                Label(L10n.format(.policyWeather, language, weatherNote[language]), systemImage: "cloud.sun")
            }
            Button(L10n.text(.policyFullDetails, language)) {
                isShowingDetails = true
            }
            .font(.caption.weight(.semibold))
        }
        .font(.caption)
        .foregroundStyle(Color.nlMuted)
        .sheet(isPresented: $isShowingDetails) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let deadline = summary.freeCancellationUntil {
                            Text(L10n.format(.policyFreeCancellationUntil, language, L10n.date(deadline, template: "yMMMd", language)))
                        }
                        if let weatherNote = summary.weatherNote {
                            Text(L10n.format(.policyWeather, language, weatherNote[language]))
                        }
                    }
                    .font(.body)
                    .foregroundStyle(Color.nlDeep)
                    .padding(NLMetrics.pagePadding)
                }
                .navigationTitle(L10n.text(.policyBeforeBooking, language))
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}
