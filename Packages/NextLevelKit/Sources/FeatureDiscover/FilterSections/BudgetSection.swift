import SwiftUI
import CoreModels
import AppStrings

struct BudgetSection: View {
    @Binding var budget: BudgetLimit?
    let language: AppLanguage

    var body: some View {
        Section {
            Picker(L10n.text(.filterBudget, language), selection: $budget) {
                Text(L10n.text(.filterAny, language)).tag(BudgetLimit?.none)
                ForEach(BudgetLimit.allCases) { budget in
                    Text(L10n.name(budget, language)).tag(BudgetLimit?.some(budget))
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        } header: {
            Text(L10n.text(.filterBudget, language))
        }
    }
}
