import Foundation
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published private(set) var errorMessage: String?

    private let deleteAquariumUseCase: DeleteAquariumUseCase

    init(deleteAquariumUseCase: DeleteAquariumUseCase) {
        self.deleteAquariumUseCase = deleteAquariumUseCase
    }

    func deleteAquarium(id: UUID) {
        do {
            try deleteAquariumUseCase.execute(aquariumID: id)
            errorMessage = nil
        } catch {
            errorMessage = "Не удалось удалить аквариум: \(error.localizedDescription)"
        }
    }
}
