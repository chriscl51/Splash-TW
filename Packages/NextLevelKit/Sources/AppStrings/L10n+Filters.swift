import Foundation
import CoreModels

// Names and composite text for filter options. The text itself lives in `L10n.table`.
public extension L10n {
    // MARK: - Names for filter options

    /// "Tomorrow", "This weekend", or the picked date ("Dec 8").
    static func name(_ date: DateChoice, _ language: AppLanguage) -> String {
        switch date {
        case .tomorrow: return text(.dayTomorrow, language)
        case .thisWeekend: return text(.dateThisWeekend, language)
        case .on(let day): return self.date(day, template: "MMMd", language)
        }
    }

    /// "Up to NT$1,000"
    static func name(_ budget: BudgetLimit, _ language: AppLanguage) -> String {
        format(.budgetUpTo, language, Formatting.twd(budget.maxPrice))
    }

    static func name(_ age: GuestAgeGroup, _ language: AppLanguage) -> String {
        switch age {
        case .adultsOnly: return text(.ageAdultsOnly, language)
        case .under12: return text(.ageUnder12, language)
        case .under6: return text(.ageUnder6, language)
        case .under3: return text(.ageUnder3, language)
        }
    }

    static func name(_ time: TimeOfDay, _ language: AppLanguage) -> String {
        switch time {
        case .earlyMorning: return text(.timeEarlyMorning, language)
        case .morning: return text(.timeMorning, language)
        case .afternoon: return text(.timeAfternoon, language)
        case .evening: return text(.timeEvening, language)
        }
    }

    static func name(_ swim: SwimAbility, _ language: AppLanguage) -> String {
        switch swim {
        case .cannotSwim: return text(.swimAbilityCannot, language)
        case .basic: return text(.swimAbilityBasic, language)
        case .confident: return text(.swimAbilityConfident, language)
        }
    }

    static func name(_ sort: ExperienceSort, _ language: AppLanguage) -> String {
        switch sort {
        case .recommended: return text(.sortRecommended, language)
        case .priceLowToHigh: return text(.sortPriceLow, language)
        case .nearestFirst: return text(.sortNearest, language)
        case .soonestAvailable: return text(.sortSoonest, language)
        }
    }

    /// "Within 2h of Taipei"
    static func name(_ travel: TravelLimit, from city: BaseCity, _ language: AppLanguage) -> String {
        format(.travelWithin, language, duration(minutes: travel.minutes, language), name(city, language))
    }

    // MARK: - Composite text

    /// Full month name in the app language, e.g. "April" / "4月".
    static func monthName(_ month: Int, _ language: AppLanguage) -> String {
        let formatter = DateFormatter()
        formatter.locale = language.locale
        let names = formatter.standaloneMonthSymbols ?? []
        guard (1...12).contains(month), names.count == 12 else { return "\(month)" }
        return names[month - 1]
    }

    /// "Opens in April"
    static func opensIn(month: Int, _ language: AppLanguage) -> String {
        format(.seasonOpensIn, language, monthName(month, language))
    }

    /// "1 person" / "3 people"
    static func partyCount(_ count: Int, _ language: AppLanguage) -> String {
        format(count == 1 ? .partyCountOne : .partyCountOther, language, count)
    }

    /// "Show 1 experience" / "Show 5 experiences"
    static func showCount(_ count: Int, _ language: AppLanguage) -> String {
        format(count == 1 ? .filterShowCountOne : .filterShowCountOther, language, count)
    }

    /// "Remove "This weekend" to see 4 experiences"
    static func removalSuggestion(_ label: String, count: Int, _ language: AppLanguage) -> String {
        format(count == 1 ? .emptySuggestionOne : .emptySuggestionOther, language, label, count)
    }

    /// The current value of one criterion, as the visitor would recognise it.
    static func criterionLabel(
        _ criterion: FilterCriterion,
        in filter: ExperienceFilter,
        baseCity: BaseCity,
        _ language: AppLanguage
    ) -> String {
        switch criterion {
        case .date:
            return filter.date.map { name($0, language) } ?? text(.filterDate, language)
        case .confirmedDepartures:
            return text(.filterConfirmedDepartures, language)
        case .budget:
            return filter.budget.map { name($0, language) } ?? text(.filterBudget, language)
        case .guestAge:
            return filter.guestAge.map { name($0, language) } ?? text(.filterKids, language)
        case .partySize:
            return filter.partySize.map { partyCount($0, language) } ?? text(.filterPartySize, language)
        case .timesOfDay:
            let names = TimeOfDay.allCases.filter(filter.timesOfDay.contains).map { name($0, language) }
            return names.isEmpty ? text(.filterTimeOfDay, language) : names.joined(separator: ", ")
        case .travel:
            return filter.travelLimit.map { name($0, from: baseCity, language) } ?? text(.filterTravel, language)
        case .swim:
            return name(filter.swimAbility, language)
        case .vibe:
            return filter.vibe.map { name($0, language) } ?? text(.filterVibe, language)
        case .length:
            return filter.length.map { name($0, language) } ?? text(.filterLength, language)
        case .waterType:
            return filter.waterType.map { name($0, language) } ?? text(.filterWater, language)
        }
    }
}
