import SwiftUI
import CoreModels
import AppStrings
import DesignSystem
import AppEnvironment

/// "Not sure what you want?" Three photo picks → three recommendations.
/// No place names are needed to answer.
public struct VibeMatchView: View {
    @Environment(\.appServices) private var services
    @Environment(\.appLanguage) private var language
    @Environment(\.baseCity) private var baseCity

    @State private var experiences: [Experience] = []
    @State private var step = 0
    @State private var picked: [VibeTrait] = []
    @State private var results: [Experience]?

    private let questions = VibeQuiz.standard
    private let onSelect: @MainActor (Experience) -> Void

    public init(onSelect: @escaping @MainActor (Experience) -> Void) {
        self.onSelect = onSelect
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let results {
                    resultsView(results)
                } else if questions.indices.contains(step) {
                    questionView(questions[step])
                }
            }
            .padding(NLMetrics.pagePadding)
            .animation(.easeInOut, value: step)
        }
        .background(Color.nlSand.ignoresSafeArea())
        .navigationTitle(L10n.text(.matchTitle, language))
        .task {
            if experiences.isEmpty {
                experiences = (try? await services.experiences.allExperiences()) ?? []
            }
        }
    }

    // MARK: Question

    private func questionView(_ question: VibeQuestion) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L10n.format(.matchStep, language, step + 1, questions.count))
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.nlMuted)

            ProgressView(value: Double(step), total: Double(questions.count))
                .tint(Color.nlTeal)

            Text(question.prompt[language])
                .font(.nlTitle)
                .foregroundStyle(Color.nlDeep)

            if step == 0 {
                Text(L10n.text(.matchSubtitle, language))
                    .font(.subheadline)
                    .foregroundStyle(Color.nlMuted)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(question.options) { option in
                    Button {
                        choose(option)
                    } label: {
                        optionTile(option)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .id(question.id)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
    }

    private func optionTile(_ option: VibeOption) -> some View {
        ZStack(alignment: .bottomLeading) {
            PhotoView(name: option.imageName, caption: option.label[language])
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
            Text(option.label[language])
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .padding(12)
        }
        .frame(height: 190)
        .clipShape(RoundedRectangle(cornerRadius: NLMetrics.cornerRadius, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: NLMetrics.cornerRadius, style: .continuous))
    }

    private func choose(_ option: VibeOption) {
        picked.append(contentsOf: option.traits)
        if step + 1 < questions.count {
            step += 1
        } else {
            withAnimation {
                results = VibeMatcher.recommend(from: experiences, traits: picked)
            }
        }
    }

    // MARK: Results

    private func resultsView(_ results: [Experience]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L10n.text(.matchResultsTitle, language))
                .font(.nlTitle)
                .foregroundStyle(Color.nlDeep)
            Text(L10n.text(.matchResultsBody, language))
                .font(.subheadline)
                .foregroundStyle(Color.nlMuted)

            ForEach(results) { experience in
                Button {
                    onSelect(experience)
                } label: {
                    resultRow(experience)
                }
                .buttonStyle(.plain)
            }

            Button(L10n.text(.matchRestart, language)) {
                withAnimation {
                    step = 0
                    picked = []
                    self.results = nil
                }
            }
            .buttonStyle(NLSecondaryButtonStyle())
            .padding(.top, 8)
        }
    }

    private func resultRow(_ experience: Experience) -> some View {
        NLCard {
            HStack(spacing: 14) {
                PhotoView(name: experience.heroImage, caption: experience.title[language])
                    .frame(width: 92, height: 92)
                    .clipShape(RoundedRectangle(cornerRadius: NLMetrics.smallCornerRadius, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(experience.title[language])
                        .font(.headline)
                        .foregroundStyle(Color.nlDeep)
                        .lineLimit(2)
                    Text(experience.tagline[language])
                        .font(.caption)
                        .foregroundStyle(Color.nlMuted)
                        .lineLimit(2)
                    HStack(spacing: 8) {
                        if let travel = experience.travel(from: baseCity) {
                            Text(L10n.travel(from: travel.city, minutes: travel.minutes, language))
                        }
                        Text(L10n.priceFrom(experience.priceFrom, language))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.nlOcean)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.nlMuted)
            }
        }
    }
}
