import EventKit
import Foundation
import UserNotifications

final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private let eventStore = EKEventStore()

    private init() {}

    func scheduleNotification(for reminder: Reminder, petName: String?) async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            guard granted else { return }
        } catch {
            return
        }

        center.removePendingNotificationRequests(withIdentifiers: notificationIdentifiers(for: reminder))
        guard !reminder.isCompleted else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        if let petName {
            content.body = "\(petName) · \(reminder.type.rawValue)"
        } else {
            content.body = reminder.type.rawValue
        }
        content.sound = .default

        for request in notificationRequests(for: reminder, content: content) {
            try? await center.add(request)
        }
    }

    func cancelNotification(for reminder: Reminder) {
        let identifiers = notificationIdentifiers(for: reminder)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    func syncCalendarEvent(for reminder: Reminder, petName: String?, existingIdentifier: String?) async -> String? {
        guard !reminder.isCompleted else {
            if let existingIdentifier {
                deleteCalendarEvent(identifier: existingIdentifier)
            }
            return nil
        }

        let granted = await requestCalendarAccess()
        guard granted else { return existingIdentifier }

        let event = existingIdentifier.flatMap { eventStore.event(withIdentifier: $0) } ?? EKEvent(eventStore: eventStore)
        event.calendar = eventStore.defaultCalendarForNewEvents
        event.title = reminder.title
        event.notes = [petName, reminder.type.rawValue].compactMap { $0 }.joined(separator: " · ")
        event.startDate = reminder.date
        event.endDate = reminder.date.addingTimeInterval(30 * 60)
        event.alarms = [EKAlarm(relativeOffset: 0)]
        event.recurrenceRules = recurrenceRules(for: reminder.frequency)

        do {
            try eventStore.save(event, span: .futureEvents, commit: true)
            return event.eventIdentifier
        } catch {
            return existingIdentifier
        }
    }

    func deleteCalendarEvent(identifier: String) {
        guard let event = eventStore.event(withIdentifier: identifier) else { return }
        try? eventStore.remove(event, span: .futureEvents, commit: true)
    }

    private func requestCalendarAccess() async -> Bool {
        if #available(iOS 17.0, *) {
            do {
                return try await eventStore.requestWriteOnlyAccessToEvents()
            } catch {
                return false
            }
        }

        return await withCheckedContinuation { continuation in
            eventStore.requestAccess(to: .event) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    private func notificationRequests(for reminder: Reminder, content: UNNotificationContent) -> [UNNotificationRequest] {
        switch reminder.frequency {
        case .once:
            return [
                UNNotificationRequest(
                    identifier: notificationIdentifier(for: reminder),
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: dateComponents(for: reminder, frequency: .once), repeats: false)
                )
            ]
        case .quarterly:
            return (0..<4).compactMap { index in
                guard let date = Calendar.current.date(byAdding: .month, value: index * 3, to: reminder.date) else { return nil }
                var copy = reminder
                copy.date = date
                return UNNotificationRequest(
                    identifier: "\(notificationIdentifier(for: reminder))-\(index)",
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: dateComponents(for: copy, frequency: .once), repeats: false)
                )
            }
        default:
            return [
                UNNotificationRequest(
                    identifier: notificationIdentifier(for: reminder),
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: dateComponents(for: reminder, frequency: reminder.frequency), repeats: true)
                )
            ]
        }
    }

    private func dateComponents(for reminder: Reminder, frequency: Reminder.Frequency) -> DateComponents {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)

        switch frequency {
        case .once:
            return components
        case .daily:
            components.year = nil
            components.month = nil
            components.day = nil
        case .weekly:
            components.year = nil
            components.month = nil
            components.day = nil
            components.weekday = calendar.component(.weekday, from: reminder.date)
        case .monthly:
            components.year = nil
            components.month = nil
        case .yearly:
            components.year = nil
        case .quarterly:
            break
        }

        return components
    }

    private func recurrenceRules(for frequency: Reminder.Frequency) -> [EKRecurrenceRule]? {
        switch frequency {
        case .once:
            return nil
        case .daily:
            return [EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil)]
        case .weekly:
            return [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil)]
        case .monthly:
            return [EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, end: nil)]
        case .quarterly:
            return [EKRecurrenceRule(recurrenceWith: .monthly, interval: 3, end: nil)]
        case .yearly:
            return [EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, end: nil)]
        }
    }

    private func notificationIdentifier(for reminder: Reminder) -> String {
        "pet-affinity-reminder-\(reminder.id.uuidString)"
    }

    private func notificationIdentifiers(for reminder: Reminder) -> [String] {
        [notificationIdentifier(for: reminder)] + (0..<4).map { "\(notificationIdentifier(for: reminder))-\($0)" }
    }
}
