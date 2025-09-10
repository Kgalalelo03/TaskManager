//
//  NotificationManager.swift
//  TaskManager
//
//  Created by Kgalalelo Molaudzi on 2025/09/05.
//

import Foundation
import UserNotifications

final class NotificationManager: NSObject {
    
    static let shared = NotificationManager()
    
    // MARK: - Constants
    
    private struct Constants {
        static let categoryIdentifier = "TASK_REMINDER"
        static let completeActionIdentifier = "COMPLETE_TASK"
        static let snoozeActionIdentifier = "SNOOZE_TASK"
        static let viewActionIdentifier = "VIEW_TASK"
        static let snoozeInterval: TimeInterval = 10 * 60 // 10 minutes
    }
    
    // MARK: - Properties
    
    private let center = UNUserNotificationCenter.current()
    private let taskManager = TaskManager.shared
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        center.delegate = self
        setupNotificationCategories()
    }
    
    // MARK: - Permission Management
    
    func requestNotificationPermission(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error requesting notification permission: \(error)")
                }
                completion(granted)
            }
        }
    }
    
    func checkNotificationPermission(completion: @escaping (Bool) -> Void) {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }
    
    // MARK: - Notification Setup
    
    private func setupNotificationCategories() {
        let completeAction = UNNotificationAction(
            identifier: Constants.completeActionIdentifier,
            title: "Mark Complete",
            options: [.foreground]
        )
        
        let snoozeAction = UNNotificationAction(
            identifier: Constants.snoozeActionIdentifier,
            title: "Snooze 10min",
            options: []
        )
        
        let viewAction = UNNotificationAction(
            identifier: Constants.viewActionIdentifier,
            title: "View Task",
            options: [.foreground]
        )
        
        let category = UNNotificationCategory(
            identifier: Constants.categoryIdentifier,
            actions: [completeAction, snoozeAction, viewAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        center.setNotificationCategories([category])
    }
    
    // MARK: - Task Notifications
    
    func scheduleNotification(for task: TaskManager.Task, at index: Int) {
        let content = createNotificationContent(for: task)
        
        // Schedule notification 30 minutes before due date
        let notificationDate = task.dueDate.addingTimeInterval(-30 * 60)
        
        // Only schedule if the notification time is in the future
        guard notificationDate > Date() else { return }
        
        let dateComponents = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: notificationDate
        )
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: false
        )
        
        let identifier = createNotificationIdentifier(for: task, index: index)
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func scheduleNotifications(for tasks: [TaskManager.Task]) {
        // Remove all existing notifications first
        removeAllNotifications()
        
        // Schedule new notifications for incomplete tasks
        for (index, task) in tasks.enumerated() {
            if !task.isComplete {
                scheduleNotification(for: task, at: index)
            }
        }
    }
    
    func removeNotification(for task: TaskManager.Task, at index: Int) {
        let identifier = createNotificationIdentifier(for: task, index: index)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func removeAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }
    
    // MARK: - Helper Methods
    
    private func createNotificationContent(for task: TaskManager.Task) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = "\(task.title) is due in 30 minutes"
        content.sound = .default
        content.categoryIdentifier = Constants.categoryIdentifier
        
        // Add priority-based badge
        content.badge = NSNumber(value: badgeValueForPriority(task.priority))
        
        // Add user info for handling actions
        content.userInfo = [
            "taskTitle": task.title,
            "taskDescription": task.description,
            "dueDate": task.dueDate.timeIntervalSince1970,
            "priority": task.priority.rawValue
        ]
        
        return content
    }
    
    private func createNotificationIdentifier(for task: TaskManager.Task, index: Int) -> String {
        return "task_\(index)_\(task.title.replacingOccurrences(of: " ", with: "_"))"
    }
    
    private func badgeValueForPriority(_ priority: TaskManager.Priority) -> Int {
        switch priority {
        case .high: return 3
        case .medium: return 2
        case .low: return 1
        }
    }
    
    private func scheduleSnoozeNotification(with userInfo: [AnyHashable: Any]) {
        guard let taskTitle = userInfo["taskTitle"] as? String else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder (Snoozed)"
        content.body = "\(taskTitle) reminder"
        content.sound = .default
        content.categoryIdentifier = Constants.categoryIdentifier
        content.userInfo = userInfo
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: Constants.snoozeInterval,
            repeats: false
        )
        
        let identifier = "snoozed_\(taskTitle.replacingOccurrences(of: " ", with: "_"))_\(Date().timeIntervalSince1970)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling snoozed notification: \(error)")
            }
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationManager: UNUserNotificationCenterDelegate {
    
    // Handle notification when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.alert, .sound, .badge])
    }
    
    // Handle notification actions
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        
        let userInfo = response.notification.request.content.userInfo
        
        switch response.actionIdentifier {
        case Constants.completeActionIdentifier:
            handleCompleteAction(userInfo: userInfo)
            
        case Constants.snoozeActionIdentifier:
            handleSnoozeAction(userInfo: userInfo)
            
        case Constants.viewActionIdentifier, UNNotificationDefaultActionIdentifier:
            handleViewAction(userInfo: userInfo)
            
        default:
            break
        }
        
        completionHandler()
    }
    
    // MARK: - Action Handlers
    
    private func handleCompleteAction(userInfo: [AnyHashable: Any]) {
        guard let taskTitle = userInfo["taskTitle"] as? String else { return }
        
        // Find and complete the task
        let tasks = taskManager.tasks
        if let index = tasks.firstIndex(where: { $0.title == taskTitle }) {
            taskManager.updateTask(at: index, isComplete: true)
            
            // Post notification for UI updates
            NotificationCenter.default.post(
                name: .taskUpdated,
                object: nil,
                userInfo: ["taskIndex": index]
            )
            
            // Schedule notifications for remaining tasks
            scheduleNotifications(for: taskManager.tasks)
        }
    }
    
    private func handleSnoozeAction(userInfo: [AnyHashable: Any]) {
        scheduleSnoozeNotification(with: userInfo)
    }
    
    private func handleViewAction(userInfo: [AnyHashable: Any]) {
        // Post notification to open the app and show task details
        NotificationCenter.default.post(
            name: .viewTaskFromNotification,
            object: nil,
            userInfo: userInfo
        )
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let taskUpdated = Notification.Name("taskUpdated")
    static let viewTaskFromNotification = Notification.Name("viewTaskFromNotification")
}
