import UserNotifications

enum NotificationScheduler {
    private static let reminderOffset: TimeInterval = 10 * 60

    static func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func schedule(prayers: [Prayer], tomorrowFajr: Prayer? = nil) {
        let center = UNUserNotificationCenter.current()
        // Remove all pending prayer notifications before re-scheduling to avoid
        // duplicates and to clear any stale requests from previous app versions.
        center.removeAllPendingNotificationRequests()

        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }
            let now = Date()

            for prayer in prayers where prayer.date > now {
                scheduleNotifications(for: prayer, baseName: "prayer.\(prayer.name)",
                                      now: now, center: center)
            }
            if let fajr = tomorrowFajr, fajr.date > now {
                scheduleNotifications(for: fajr, baseName: "prayer.Fajr.tomorrow",
                                      now: now, center: center)
            }
        }
    }

    // Schedules up to two notifications for a single prayer:
    // - An at-time notification exactly at prayer.date.
    // - A 10-minute reminder, only when that trigger time is still in the future.
    private static func scheduleNotifications(
        for prayer: Prayer,
        baseName: String,
        now: Date,
        center: UNUserNotificationCenter
    ) {
        enqueue(id: "\(baseName).attime",
                title: "It's time for \(prayer.name)",
                body: "Prayer time has begun.",
                at: prayer.date,
                center: center)

        let reminderDate = prayer.date.addingTimeInterval(-reminderOffset)
        if reminderDate > now {
            enqueue(id: "\(baseName).reminder",
                    title: "\(prayer.name) in 10 minutes",
                    body: "Prepare for prayer.",
                    at: reminderDate,
                    center: center)
        }
    }

    private static func enqueue(
        id: String,
        title: String,
        body: String,
        at date: Date,
        center: UNUserNotificationCenter
    ) {
        let content   = UNMutableNotificationContent()
        content.title = title
        content.body  = body
        content.sound = .default

        // UNCalendarNotificationTrigger fires when the wall clock matches these
        // components, regardless of timezone offset stored in the Date value.
        let dc      = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
