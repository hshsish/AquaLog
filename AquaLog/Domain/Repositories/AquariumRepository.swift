import Foundation

@MainActor
protocol AquariumRepository {
    func deleteAquarium(id: UUID) throws
}
