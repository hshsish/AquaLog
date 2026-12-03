import Foundation
import SwiftData

@MainActor
final class SwiftDataAquariumRepository: AquariumRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func deleteAquarium(id: UUID) throws {
        let measurements = try context.fetch(FetchDescriptor<WaterMeasurement>())
        measurements.filter { $0.aquariumID == id }.forEach(context.delete)

        let livestock = try context.fetch(FetchDescriptor<Livestock>())
        livestock.filter { $0.aquariumID == id }.forEach(context.delete)

        let plants = try context.fetch(FetchDescriptor<AquariumPlant>())
        plants.filter { $0.aquariumID == id }.forEach(context.delete)

        let entries = try context.fetch(FetchDescriptor<JournalEntry>())
        entries.filter { $0.aquariumID == id }.forEach(context.delete)

        let tasks = try context.fetch(FetchDescriptor<CareTask>())
        tasks.filter { $0.aquariumID == id }.forEach(context.delete)

        let expenses = try context.fetch(FetchDescriptor<Expense>())
        expenses.filter { $0.aquariumID == id }.forEach(context.delete)

        let descriptor = FetchDescriptor<Aquarium>(
            predicate: #Predicate { $0.id == id }
        )
        if let aquarium = try context.fetch(descriptor).first {
            context.delete(aquarium)
        }
        try context.save()
    }
}
