import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// Shown when nothing matches. Offers removing the single most helpful filter
/// when there is one, and always offers clearing everything.
struct DiscoverEmptyState: View {
    let language: AppLanguage
    /// e.g. "Remove "This weekend" to see 4 experiences"; nil when no single removal helps.
    let suggestionText: String?
    let onApplySuggestion: @MainActor () -> Void
    let onReset: @MainActor () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "water.waves")
                .font(.system(size: 44))
                .foregroundStyle(Color.nlTeal)
            Text(L10n.text(.emptyFilterTitle, language))
                .font(.nlTitle)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            if let suggestionText {
                Button(suggestionText) { onApplySuggestion() }
                    .buttonStyle(NLPrimaryButtonStyle())
                    .lineLimit(2)
                Button(L10n.text(.emptyFilterReset, language)) { onReset() }
                    .buttonStyle(NLSecondaryButtonStyle(tint: .white))
            } else {
                Text(L10n.text(.emptyFilterBody, language))
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                Button(L10n.text(.emptyFilterReset, language)) { onReset() }
                    .buttonStyle(NLPrimaryButtonStyle())
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
