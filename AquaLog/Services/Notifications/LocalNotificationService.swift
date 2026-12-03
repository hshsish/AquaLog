import Foundation
import UserNotifications

@MainActor
enum LocalNotificationService {
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound, .badge])
            } catch {
                return false
            }
        @unknown default:
            return false
        }
    }

    static func schedule(task: CareTask) async throws {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()

        guard settings.authorizationStatus == .authorized ||
              settings.authorizationStatus == .provisional ||
              settings.authorizationStatus == .ephemeral else {
            throw LocalNotificationError.permissionNotGranted
        }

        let content = UNMutableNotificationContent()
        content.title = "AquaLog · \(task.category)"
        content.body = task.title
        content.sound = .default

        let calendar = Calendar.current
        var components: DateComponents

        switch task.repeats {
        case "Ежедневно":
            components = calendar.dateComponents([.hour, .minute], from: task.dueDate)
            components.calendar = calendar
            components.timeZone = calendar.timeZone
        case "Еженедельно":
            components = calendar.dateComponents([.weekday, .hour, .minute], from: task.dueDate)
            components.calendar = calendar
            components.timeZone = calendar.timeZone
        case "Ежемесячно":
            components = calendar.dateComponents([.day, .hour, .minute], from: task.dueDate)
            components.calendar = calendar
            components.timeZone = calendar.timeZone
        default:
            guard task.dueDate > .now else {
                throw LocalNotificationError.dateIsInThePast
            }
            components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: task.dueDate)
            components.calendar = calendar
            components.timeZone = calendar.timeZone
        }

        let repeats = !task.repeats.isEmpty
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats)
        let identifier = task.id.uuidString

        // Replacing the same identifier prevents duplicate notifications after editing/rescheduling.
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try await center.add(request)
    }

    static func cancel(taskID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [taskID.uuidString])
    }

    static func reschedule(tasks: [CareTask]) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized ||
              settings.authorizationStatus == .provisional ||
              settings.authorizationStatus == .ephemeral else { return }

        for task in tasks where !task.isDone {
            do {
                try await schedule(task: task)
            } catch {
                // A stale or invalid task should not prevent other reminders from being restored.
                continue
            }
        }
    }
}

enum LocalNotificationError: LocalizedError {
    case permissionNotGranted
    case dateIsInThePast

    var errorDescription: String? {
        switch self {
        case .permissionNotGranted:
            return "Нет разрешения на отправку уведомлений"
        case .dateIsInThePast:
            return "Дата напоминания уже прошла"
        }
    }
}

final class AquaLogNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = AquaLogNotificationDelegate()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
