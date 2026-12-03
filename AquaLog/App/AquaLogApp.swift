import SwiftUI
import SwiftData
import UserNotifications

@main
struct AquaLogApp: App {
    init() {
        UNUserNotificationCenter.current().delegate = AquaLogNotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Aquarium.self,
            WaterMeasurement.self,
            Livestock.self,
            AquariumPlant.self,
            JournalEntry.self,
            CareTask.self,
            Expense.self
        ])
    }
}
