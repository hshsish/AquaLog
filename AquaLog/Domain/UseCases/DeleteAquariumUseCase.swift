import Foundation

@MainActor
final class DeleteAquariumUseCase {
    private let repository: AquariumRepository

    init(repository: AquariumRepository) {
        self.repository = repository
    }

    func execute(aquariumID: UUID) throws {
        try repository.deleteAquarium(id: aquariumID)
    }
}
