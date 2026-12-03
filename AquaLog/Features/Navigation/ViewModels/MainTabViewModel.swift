import Foundation
import Combine

enum MainTab: String, CaseIterable, Identifiable {
    case home = "Главная"
    case water = "Вода"
    case life = "Жизнь"
    case insights = "Аналитика"
    case events = "События"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .home: "square.grid.2x2.fill"
        case .water: "drop.fill"
        case .life: "fish.fill"
        case .insights: "chart.xyaxis.line"
        case .events: "calendar"
        }
    }
}

@MainActor
final class MainTabViewModel: ObservableObject {
    @Published var selectedTab: MainTab = .home
    @Published var selectedAquariumID: UUID?

    func selectAquarium(_ id: UUID) {
        selectedAquariumID = id
    }

    func selectTab(_ tab: MainTab) {
        selectedTab = tab
    }
}
