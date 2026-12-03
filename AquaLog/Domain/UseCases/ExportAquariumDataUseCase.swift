import Foundation

@MainActor
final class ExportAquariumDataUseCase {
    private let repository: AquariumExportRepository

    init(repository: AquariumExportRepository) {
        self.repository = repository
    }

    func execute() throws -> String {
        let snapshot = try repository.makeSnapshot()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(snapshot)
        guard let json = String(data: data, encoding: .utf8) else {
            throw ExportError.invalidUTF8
        }
        return json
    }
}

enum ExportError: Error {
    case invalidUTF8
}
