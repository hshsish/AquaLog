import Foundation
import Combine

@MainActor
final class WelcomeViewModel: ObservableObject {
    @Published private(set) var currentStep = 0

    let slides: [WelcomeSlide] = [
        WelcomeSlide(
            eyebrow: "LIVING ECOSYSTEM JOURNAL",
            title: "Ваша подводная экосистема в идеальном балансе",
            description: "Контролируйте химию воды, здоровье обитателей и рост растений в едином спокойном пространстве."
        ),
        WelcomeSlide(
            eyebrow: "INTELLIGENT WATER ANALYTICS",
            title: "Точные графики и умные подсказки",
            description: "Отслеживайте динамику pH, GH, KH и нитратов, замечайте изменения и получайте рекомендации на основе своей истории."
        ),
        WelcomeSlide(
            eyebrow: "EFFORTLESS CARE ROUTINE",
            title: "Дневник, задачи и расходы в одно касание",
            description: "Планируйте уход, сохраняйте важные события и следите за расходами — без сложных таблиц."
        )
    ]

    var isLastStep: Bool { currentStep == slides.count - 1 }
    var currentSlide: WelcomeSlide { slides[currentStep] }

    func selectStep(_ step: Int) {
        guard slides.indices.contains(step) else { return }
        currentStep = step
    }

    func advance() -> Bool {
        guard !isLastStep else { return true }
        currentStep += 1
        return false
    }
}

struct WelcomeSlide: Identifiable {
    let id = UUID()
    let eyebrow: String
    let title: String
    let description: String
}
