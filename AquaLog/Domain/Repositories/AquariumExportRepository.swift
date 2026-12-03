import Foundation

@MainActor
protocol AquariumExportRepository {
    func makeSnapshot() throws -> AquariumExportSnapshot
}
