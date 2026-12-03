import Foundation

struct AquariumExportSnapshot: Codable {
    let exportedAt: Date
    let aquariums: [AquariumExportDTO]
    let waterMeasurements: [WaterMeasurementExportDTO]
    let livestock: [LivestockExportDTO]
    let plants: [PlantExportDTO]
    let journalEntries: [JournalEntryExportDTO]
    let careTasks: [CareTaskExportDTO]
    let expenses: [ExpenseExportDTO]
}

struct AquariumExportDTO: Codable {
    let id: UUID
    let name: String
    let volume: Double
    let kind: String
    let notes: String
    let createdAt: Date
}

struct WaterMeasurementExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let date: Date
    let temperature: Double?
    let ph: Double?
    let gh: Double?
    let kh: Double?
    let ammonia: Double?
    let nitrite: Double?
    let nitrate: Double?
    let phosphate: Double?
    let tds: Double?
    let oxygen: Double?
    let note: String
}

struct LivestockExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let name: String
    let species: String
    let count: Int
    let addedAt: Date
    let health: String
    let notes: String
}

struct PlantExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let name: String
    let quantity: Int
    let plantedAt: Date
    let notes: String
}

struct JournalEntryExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let date: Date
    let category: String
    let title: String
    let details: String
}

struct CareTaskExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let title: String
    let category: String
    let dueDate: Date
    let isDone: Bool
    let repeats: String
}

struct ExpenseExportDTO: Codable {
    let id: UUID
    let aquariumID: UUID
    let title: String
    let category: String
    let amount: Double
    let date: Date
    let note: String
}
