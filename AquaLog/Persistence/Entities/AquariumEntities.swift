import Foundation
import SwiftData

@Model
final class Aquarium {
    var id: UUID
    var name: String
    var volume: Double
    var kind: String
    var notes: String
    var createdAt: Date
    var photoData: Data?

    init(name: String, volume: Double, kind: String, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.volume = volume
        self.kind = kind
        self.notes = notes
        self.createdAt = .now
    }
}

@Model
final class WaterMeasurement {
    var id: UUID
    var aquariumID: UUID
    var date: Date
    var temperature: Double?
    var ph: Double?
    var gh: Double?
    var kh: Double?
    var ammonia: Double?
    var nitrite: Double?
    var nitrate: Double?
    var phosphate: Double?
    var tds: Double?
    var oxygen: Double?
    var note: String

    init(aquariumID: UUID, date: Date = .now, temperature: Double? = nil,
         ph: Double? = nil, gh: Double? = nil, kh: Double? = nil,
         ammonia: Double? = nil, nitrite: Double? = nil, nitrate: Double? = nil,
         phosphate: Double? = nil, tds: Double? = nil, oxygen: Double? = nil,
         note: String = "") {
        self.id = UUID(); self.aquariumID = aquariumID; self.date = date
        self.temperature = temperature; self.ph = ph; self.gh = gh; self.kh = kh
        self.ammonia = ammonia; self.nitrite = nitrite; self.nitrate = nitrate
        self.phosphate = phosphate; self.tds = tds; self.oxygen = oxygen; self.note = note
    }
}

@Model
final class Livestock {
    var id: UUID
    var aquariumID: UUID
    var name: String
    var species: String
    var count: Int
    var addedAt: Date
    var health: String
    var notes: String
    init(aquariumID: UUID, name: String, species: String, count: Int, health: String, notes: String) {
        self.id = UUID(); self.aquariumID = aquariumID; self.name = name
        self.species = species; self.count = count; self.addedAt = .now
        self.health = health; self.notes = notes
    }
}

@Model
final class AquariumPlant {
    var id: UUID
    var aquariumID: UUID
    var name: String
    var quantity: Int
    var plantedAt: Date
    var notes: String
    init(aquariumID: UUID, name: String, quantity: Int, notes: String) {
        self.id = UUID(); self.aquariumID = aquariumID; self.name = name
        self.quantity = quantity; self.plantedAt = .now; self.notes = notes
    }
}

@Model
final class JournalEntry {
    var id: UUID
    var aquariumID: UUID
    var date: Date
    var category: String
    var title: String
    var details: String
    init(aquariumID: UUID, category: String, title: String, details: String) {
        self.id = UUID(); self.aquariumID = aquariumID; self.date = .now
        self.category = category; self.title = title; self.details = details
    }
}

@Model
final class CareTask {
    var id: UUID
    var aquariumID: UUID
    var title: String
    var category: String
    var dueDate: Date
    var isDone: Bool
    var repeats: String
    init(aquariumID: UUID, title: String, category: String, dueDate: Date, repeats: String) {
        self.id = UUID(); self.aquariumID = aquariumID; self.title = title
        self.category = category; self.dueDate = dueDate; self.isDone = false; self.repeats = repeats
    }
}

@Model
final class Expense {
    var id: UUID
    var aquariumID: UUID
    var title: String
    var category: String
    var amount: Double
    var date: Date
    var note: String
    init(aquariumID: UUID, title: String, category: String, amount: Double, note: String) {
        self.id = UUID(); self.aquariumID = aquariumID; self.title = title
        self.category = category; self.amount = amount; self.date = .now; self.note = note
    }
}

