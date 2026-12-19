import SwiftUI
import CoreModels
import AppStrings

/// Any / Tomorrow / This weekend / Pick a date. Presets that cover no bookable day
/// are hidden; the calendar runs from the earliest bookable day to 90 days ahead.
struct DateSection: View {
    @Binding var date: DateChoice?
    @Binding var confirmedDeparturesOnly: Bool
    let language: AppLanguage
    let now: Date
    /// False in the quick "Pick a date" sheet, which shows only the calendar.
    var showsPresets = true

    /// Which row is selected; a picked date is one row whatever the day.
    private enum Mode: Hashable {
        case any
        case preset(DateChoice)
        case picked
    }

    var body: some View {
        Section {
            if showsPresets {
                Picker(L10n.text(.filterDate, language), selection: mode) {
                    Text(L10n.text(.filterAny, language)).tag(Mode.any)
                    ForEach(DateChoice.availableOptions(now: now), id: \.self) { choice in
                        Text(L10n.name(choice, language)).tag(Mode.preset(choice))
                    }
                    Text(L10n.text(.datePick, language)).tag(Mode.picked)
                }
                .pickerStyle(.inline)
                .labelsHidden()
                Toggle(L10n.text(.filterConfirmedDepartures, language), isOn: $confirmedDeparturesOnly)
            }

            if !showsPresets || mode.wrappedValue == .picked {
                DatePicker(
                    L10n.text(.datePick, language),
                    selection: day,
                    in: DateChoice.pickableRange(now: now),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .environment(\.timeZone, TaipeiTime.timeZone)
                .environment(\.calendar, TaipeiTime.calendar)
            }
        } header: {
            if showsPresets {
                Text(L10n.text(.filterDate, language))
            }
        }
    }

    private var mode: Binding<Mode> {
        Binding(
            get: {
                switch date {
                case nil: return .any
                case .on?: return .picked
                case let choice?: return .preset(choice)
                }
            },
            set: { newMode in
                switch newMode {
                case .any: date = nil
                case .preset(let choice): date = choice
                case .picked: date = .on(DateChoice.calendarDay(for: date, now: now))
                }
            }
        )
    }

    private var day: Binding<Date> {
        Binding(
            get: { DateChoice.calendarDay(for: date, now: now) },
            set: { date = .on(TaipeiTime.calendar.startOfDay(for: $0)) }
        )
    }
}
