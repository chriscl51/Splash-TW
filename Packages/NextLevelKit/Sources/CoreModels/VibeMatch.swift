import Foundation

/// What a picked photo says about the visitor.
public enum VibeTrait: String, Codable, Sendable, Hashable {
    case sea, river, lake, hotSpring
    case calm, adrenaline
    case halfDay, fullDay
}

public struct VibeOption: Identifiable, Hashable, Sendable {
    public let id: String
    /// Asset name of the photo shown for this choice. Reuses experience photos
    /// so the quiz needs no extra images.
    public let imageName: String
    public let label: LocalizedText
    public let traits: [VibeTrait]

    public init(id: String, imageName: String, label: LocalizedText, traits: [VibeTrait]) {
        self.id = id
        self.imageName = imageName
        self.label = label
        self.traits = traits
    }
}

public struct VibeQuestion: Identifiable, Hashable, Sendable {
    public let id: String
    public let prompt: LocalizedText
    public let options: [VibeOption]

    public init(id: String, prompt: LocalizedText, options: [VibeOption]) {
        self.id = id
        self.prompt = prompt
        self.options = options
    }
}

public enum VibeQuiz {
    /// Three photo picks → three recommendations.
    public static let standard: [VibeQuestion] = [
        VibeQuestion(
            id: "water",
            prompt: LocalizedText(
                en: "Which water is calling you?",
                zh: "哪一種水在召喚你？",
                ja: "どの水に惹かれますか？",
                ko: "어떤 물이 끌리나요?"
            ),
            options: [
                VibeOption(
                    id: "sea", imageName: "exp_xiaoliuqiu_hero",
                    label: LocalizedText(en: "Clear blue sea", zh: "清澈的藍色大海", ja: "透き通った青い海", ko: "맑고 푸른 바다"),
                    traits: [.sea]
                ),
                VibeOption(
                    id: "river", imageName: "exp_wulai_hero",
                    label: LocalizedText(en: "Wild mountain river", zh: "奔流的山間溪谷", ja: "山あいの渓流", ko: "거친 계곡물"),
                    traits: [.river]
                ),
                VibeOption(
                    id: "lake", imageName: "exp_sunmoonlake_hero",
                    label: LocalizedText(en: "Still misty lake", zh: "靜謐的霧中湖泊", ja: "霧に包まれた静かな湖", ko: "안개 낀 고요한 호수"),
                    traits: [.lake, .calm]
                ),
                VibeOption(
                    id: "hotspring", imageName: "exp_jiaoxi_hero",
                    label: LocalizedText(en: "Steaming hot spring", zh: "冒著熱氣的溫泉", ja: "湯けむりの温泉", ko: "김이 오르는 온천"),
                    traits: [.hotSpring, .calm]
                )
            ]
        ),
        VibeQuestion(
            id: "feeling",
            prompt: LocalizedText(
                en: "How do you want to feel?",
                zh: "你想要什麼樣的感覺？",
                ja: "どんな気分になりたいですか？",
                ko: "어떤 기분을 느끼고 싶나요?"
            ),
            options: [
                VibeOption(
                    id: "calm", imageName: "exp_kenting_hero",
                    label: LocalizedText(en: "Totally relaxed", zh: "完全放鬆", ja: "とことんリラックス", ko: "완전히 편안하게"),
                    traits: [.calm]
                ),
                VibeOption(
                    id: "thrill", imageName: "exp_xiuguluan_hero",
                    label: LocalizedText(en: "Heart racing", zh: "心跳加速", ja: "ドキドキしたい", ko: "심장이 두근두근"),
                    traits: [.adrenaline]
                )
            ]
        ),
        VibeQuestion(
            id: "time",
            prompt: LocalizedText(
                en: "How much time do you have?",
                zh: "你有多少時間？",
                ja: "時間はどれくらいありますか？",
                ko: "시간이 얼마나 있나요?"
            ),
            options: [
                VibeOption(
                    id: "half", imageName: "exp_longdong_hero",
                    label: LocalizedText(en: "Half a day", zh: "半天", ja: "半日", ko: "반나절"),
                    traits: [.halfDay]
                ),
                VibeOption(
                    id: "full", imageName: "exp_qingshui_1",
                    label: LocalizedText(en: "A whole day", zh: "一整天", ja: "まる一日", ko: "하루 종일"),
                    traits: [.fullDay]
                )
            ]
        )
    ]
}

public enum VibeMatcher {
    /// Water type matters most (+3), then the feeling (+2), then time (+1).
    public static func score(_ experience: Experience, traits: [VibeTrait]) -> Int {
        traits.reduce(0) { total, trait in
            switch trait {
            case .sea: return total + (experience.waterType == .sea ? 3 : 0)
            case .river: return total + (experience.waterType == .river ? 3 : 0)
            case .lake: return total + (experience.waterType == .lake ? 3 : 0)
            case .hotSpring: return total + (experience.waterType == .hotSpring ? 3 : 0)
            case .calm: return total + (experience.vibe == .chill ? 2 : 0)
            case .adrenaline: return total + (experience.vibe == .thrill ? 2 : 0)
            case .halfDay: return total + (experience.length == .halfDay ? 1 : 0)
            case .fullDay: return total + (experience.length == .fullDay ? 1 : 0)
            }
        }
    }

    /// Best matches first; ties go to the cheaper experience, then by id for stable results.
    public static func recommend(from experiences: [Experience], traits: [VibeTrait], limit: Int = 3) -> [Experience] {
        experiences
            .map { (experience: $0, score: score($0, traits: traits)) }
            .sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                if lhs.experience.priceFrom != rhs.experience.priceFrom {
                    return lhs.experience.priceFrom < rhs.experience.priceFrom
                }
                return lhs.experience.id < rhs.experience.id
            }
            .prefix(limit)
            .map(\.experience)
    }
}
