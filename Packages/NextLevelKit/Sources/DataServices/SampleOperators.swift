import Foundation
import CoreModels

// Ref: fictional school-project operator records; no real company, registration, or contact details.
enum SampleOperators {
    private static func text(_ value: String) -> LocalizedText {
        LocalizedText(en: value, zh: value, ja: value, ko: value)
    }

    private static let insurance = InsuranceInfo(
        insurer: text("Public liability + personal accident insurance (sample)"),
        validUntil: TaipeiTime.calendar.date(from: DateComponents(year: 2027, month: 6, day: 30))!
    )

    private static let waterCertification = text("Lifeguard- and instructor-certified guides (sample)")
    private static let hotSpringCertification = text("Licensed hot spring operator (sample)")

    private static func make(
        _ name: String,
        registration: String,
        contactSuffix: String,
        isHotSpring: Bool = false
    ) -> OperatorInfo {
        OperatorInfo(
            name: text(name),
            registrationNumber: registration,
            insurance: insurance,
            certificationNote: isHotSpring ? hotSpringCertification : waterCertification,
            contactPhone: "+886-0-0000-\(contactSuffix) (sample)",
            contactLineOrEmail: "@sample-\(contactSuffix)",
            isSampleData: true
        )
    }

    static let byExperienceID: [String: OperatorInfo] = [
        "xiaoliuqiu-turtles": make("Blue Turtle Marine Club", registration: "SAMPLE-REG-0001", contactSuffix: "0001"),
        "kenting-reef": make("Kenting Reef Lab", registration: "SAMPLE-REG-0002", contactSuffix: "0002"),
        "guishan-whales": make("Turtle Island Boat Tours", registration: "SAMPLE-REG-0003", contactSuffix: "0003"),
        "xiuguluan-rafting": make("Ruisui River Riders", registration: "SAMPLE-REG-0004", contactSuffix: "0004"),
        "qingshui-kayak": make("Cliffside Paddle Co.", registration: "SAMPLE-REG-0005", contactSuffix: "0005"),
        "sunmoonlake-sup": make("Lakeside Dawn SUP", registration: "SAMPLE-REG-0006", contactSuffix: "0006"),
        "longdong-snorkel": make("Northeast Reef Divers", registration: "SAMPLE-REG-0007", contactSuffix: "0007"),
        "wulai-canyoning": make("Wulai Canyon Crew", registration: "SAMPLE-REG-0008", contactSuffix: "0008"),
        "waiao-surf": make("Wai'ao Wave School", registration: "SAMPLE-REG-0009", contactSuffix: "0009"),
        "bitan-sup": make("Bitan Paddle House", registration: "SAMPLE-REG-0010", contactSuffix: "0010"),
        "jiaoxi-hotspring": make("Jiaoxi Spring House", registration: "SAMPLE-REG-0011", contactSuffix: "0011", isHotSpring: true),
        "guanziling-mud": make("Guanziling Mud Bath Retreat", registration: "SAMPLE-REG-0012", contactSuffix: "0012", isHotSpring: true)
    ]
}
