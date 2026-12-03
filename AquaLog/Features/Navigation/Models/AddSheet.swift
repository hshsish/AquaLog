import Foundation

enum AddSheet: String, Identifiable {
    case aquarium, water, fish, plant, journal, task, expense
    var id: String { rawValue }
}

