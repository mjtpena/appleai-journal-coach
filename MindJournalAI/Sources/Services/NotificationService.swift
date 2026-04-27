import UserNotifications

enum NotificationService {
    static func requestPermissionAndSchedule() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            scheduleDailyReminder()
        }
    }

    static func scheduleDailyReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Time to reflect 📔"
        content.body = "Mia is waiting to hear about your day."
        content.sound = .default

        var components = DateComponents()
        components.hour = 21
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily-journal", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
