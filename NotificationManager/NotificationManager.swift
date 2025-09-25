import Foundation
import UserNotifications

class NotificationManager {
    
    static let instance = NotificationManager() // Singleton
    
    // Request authorization to send notifications
    func requestAuthorization() {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        UNUserNotificationCenter.current().requestAuthorization(options: options) { (success, error) in
            if let error = error {
                print("ERROR: \(error)")
            } else {
                print("SUCCESS: Notification permissions granted.")
            }
        }
    }
    
    // Schedule a new notification for a task
    func scheduleNotification(for task: TaskItem) {
        guard let taskId = task.id, let taskTitle = task.title, let dueDate = task.dueDate else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder!"
        content.subtitle = taskTitle
        content.sound = .default
        content.badge = 1 // This sets the badge when the notification arrives
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: taskId.uuidString,
            content: content,
            trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
        print("Notification scheduled for task: \(taskTitle) at \(dueDate)")
    }
    
    // Cancel an existing notification
    func cancelNotification(for task: TaskItem) {
        guard let taskId = task.id else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskId.uuidString])
        print("Notification cancelled for task: \(task.title ?? "N/A")")
    }
    
    // --- NEW FUNCTION TO CLEAR THE BADGE ---
    func clearBadge() {
        // Asynchronously set the badge count to 0
        UNUserNotificationCenter.current().setBadgeCount(0) { error in
            if let error = error {
                print("Error clearing badge: \(error)")
            } else {
                print("Badge cleared successfully.")
            }
        }
    }
}
