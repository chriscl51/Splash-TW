import SwiftUI
import CoreModels
import AppStrings
import DesignSystem

struct BeforeYouBookSection: View {
    let experience: Experience
    let language: AppLanguage
    @State private var isOperatorExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            NLSectionTitle(L10n.text(.policyBeforeBooking, language))
            NLCard {
                VStack(alignment: .leading, spacing: 10) {
                    if let weather = experience.weatherPolicy {
                        Label(L10n.format(.policyWeather, language, weather.note[language]), systemImage: "cloud.sun")
                            .font(.subheadline)
                            .foregroundStyle(Color.nlDeep)
                    }
                    if let refund = experience.refundPolicy {
                        ForEach(refund.tiers, id: \.self) { tier in
                            Text(L10n.format(.policyRefundTier, language, tier.daysBefore, tier.refundPercent))
                                .font(.subheadline)
                                .foregroundStyle(Color.nlDeep)
                        }
                    }
                    if let operatorInfo = experience.operatorInfo {
                        DisclosureGroup(L10n.text(.policyAboutOperator, language), isExpanded: $isOperatorExpanded) {
                            OperatorDetails(operatorInfo: operatorInfo, language: language)
                                .padding(.top, 8)
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.nlDeep)
                    }
                }
            }
        }
    }
}

private struct OperatorDetails: View {
    let operatorInfo: OperatorInfo
    let language: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(operatorInfo.name[language]).font(.headline)
            Text(L10n.format(.policyRegistration, language, operatorInfo.registrationNumber))
            if let insurance = operatorInfo.insurance {
                Text(L10n.format(.policyInsurance, language, L10n.date(insurance.validUntil, template: "yMMMd", language)))
            }
            if let certification = operatorInfo.certificationNote {
                Text(L10n.format(.policyCertification, language, certification[language]))
            }
            if let phone = operatorInfo.contactPhone {
                Text(L10n.format(.policyContact, language, phone))
            }
            if let lineOrEmail = operatorInfo.contactLineOrEmail {
                Text(lineOrEmail)
            }
        }
        .font(.subheadline)
        .foregroundStyle(Color.nlMuted)
    }
}
