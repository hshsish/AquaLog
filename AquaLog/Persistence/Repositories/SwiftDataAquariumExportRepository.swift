import Foundation
import SwiftData

@MainActor
final class SwiftDataAquariumExportRepository: AquariumExportRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func makeSnapshot() throws -> AquariumExportSnapshot {
        let aquariums = try context.fetch(FetchDescriptor<Aquarium>())
        let measurements = try context.fetch(FetchDescriptor<WaterMeasurement>())
        let livestock = try context.fetch(FetchDescriptor<Livestock>())
        let plants = try context.fetch(FetchDescriptor<AquariumPlant>())
        let journalEntries = try context.fetch(FetchDescriptor<JournalEntry>())
        let careTasks = try context.fetch(FetchDescriptor<CareTask>())
        let expenses = try context.fetch(FetchDescriptor<Expense>())

        let aquariumDTOs = aquariums.map(makeAquariumDTO)
        let measurementDTOs = measurements.map(makeMeasurementDTO)
        let livestockDTOs = livestock.map(makeLivestockDTO)
        let plantDTOs = plants.map(makePlantDTO)
        let journalDTOs = journalEntries.map(makeJournalDTO)
        let taskDTOs = careTasks.map(makeTaskDTO)
        let expenseDTOs = expenses.map(makeExpenseDTO)

        return AquariumExportSnapshot(
            exportedAt: .now,
            aquariums: aquariumDTOs,
            waterMeasurements: measurementDTOs,
            livestock: livestockDTOs,
            plants: plantDTOs,
            journalEntries: journalDTOs,
            careTasks: taskDTOs,
            expenses: expenseDTOs
        )
    }

    private func makeAquariumDTO(_ item: Aquarium) -> AquariumExportDTO {
        AquariumExportDTO(
            id: item.id,
            name: item.name,
            volume: item.volume,
            kind: item.kind,
            notes: item.notes,
            createdAt: item.createdAt
        )
    }

    private func makeMeasurementDTO(_ item: WaterMeasurement) -> WaterMeasurementExportDTO {
        WaterMeasurementExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            date: item.date,
            temperature: item.temperature,
            ph: item.ph,
            gh: item.gh,
            kh: item.kh,
            ammonia: item.ammonia,
            nitrite: item.nitrite,
            nitrate: item.nitrate,
            phosphate: item.phosphate,
            tds: item.tds,
            oxygen: item.oxygen,
            note: item.note
        )
    }

    private func makeLivestockDTO(_ item: Livestock) -> LivestockExportDTO {
        LivestockExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            name: item.name,
            species: item.species,
            count: item.count,
            addedAt: item.addedAt,
            health: item.health,
            notes: item.notes
        )
    }

    private func makePlantDTO(_ item: AquariumPlant) -> PlantExportDTO {
        PlantExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            name: item.name,
            quantity: item.quantity,
            plantedAt: item.plantedAt,
            notes: item.notes
        )
    }

    private func makeJournalDTO(_ item: JournalEntry) -> JournalEntryExportDTO {
        JournalEntryExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            date: item.date,
            category: item.category,
            title: item.title,
            details: item.details
        )
    }

    private func makeTaskDTO(_ item: CareTask) -> CareTaskExportDTO {
        CareTaskExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            title: item.title,
            category: item.category,
            dueDate: item.dueDate,
            isDone: item.isDone,
            repeats: item.repeats
        )
    }

    private func makeExpenseDTO(_ item: Expense) -> ExpenseExportDTO {
        ExpenseExportDTO(
            id: item.id,
            aquariumID: item.aquariumID,
            title: item.title,
            category: item.category,
            amount: item.amount,
            date: item.date,
            note: item.note
        )
    }
}
