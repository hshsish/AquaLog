import SwiftData

@MainActor
enum AppDependencies {
    static func makeExportViewModel(context: ModelContext) -> ExportViewModel {
        let repository = SwiftDataAquariumExportRepository(context: context)
        let useCase = ExportAquariumDataUseCase(repository: repository)
        return ExportViewModel(useCase: useCase)
    }

    static func makeSettingsViewModel(context: ModelContext) -> SettingsViewModel {
        let repository = SwiftDataAquariumRepository(context: context)
        let useCase = DeleteAquariumUseCase(repository: repository)
        return SettingsViewModel(deleteAquariumUseCase: useCase)
    }
}
