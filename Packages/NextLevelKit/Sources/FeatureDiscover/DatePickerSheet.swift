import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

/// "Pick a date…" from the quick filter bar: just the calendar, then Done.
struct DatePickerSheet: View {
    @Binding var filter: ExperienceFilter
    let language: AppLanguage
    let now: Date

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                DateSection(date: $filter.date, confirmedDeparturesOnly: .constant(false), language: language, now: now, showsPresets: false)
            }
            .navigationTitle(L10n.text(.datePick, language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.text(.done, language)) {
                        // Done confirms the day on screen, even if the visitor didn't move the calendar.
                        filter.date = .on(DateChoice.calendarDay(for: filter.date, now: now))
                        dismiss()
                    }
                }
            }
            .tint(Color.nlTeal)
        }
        .presentationDetents([.medium])
    }
}
