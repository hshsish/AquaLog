import Foundation
import Combine

@MainActor
final class ExportViewModel: ObservableObject {
    @Published private(set) var exportJSON = ""
    @Published private(set) var errorMessage: String?

    private let useCase: ExportAquariumDataUseCase

    init(useCase: ExportAquariumDataUseCase) {
        self.useCase = useCase
    }

    func prepareExport() {
        do {
            exportJSON = try useCase.execute()
            errorMessage = nil
        } catch {
            errorMessage = "Не удалось подготовить экспорт: \(error.localizedDescription)"
        }
    }
}
