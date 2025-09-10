import UIKit
import FSCalendar

final class CalendarViewController: UIViewController {
    
    // MARK: - IBOutlets
    
    @IBOutlet private weak var eventCalendar: FSCalendar!
    
    // MARK: - Properties
    
    private var tasks: [TaskManager.Task] = []
    private let taskManager = TaskManager.shared
    
    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadTasks()
    }
    
    // MARK: - Setup Methods
    
    private func setupView() {
        setupNavigationBar()
        setupCalendar()
        setupAccessibility()
    }
    
    private func setupNavigationBar() {
        navigationItem.title = "Task Calendar"
        navigationItem.accessibilityLabel = "Task Calendar"
    }
    
    private func setupCalendar() {
        eventCalendar.delegate = self
        eventCalendar.dataSource = self
        setupCalendarLayout()
        setupCalendarAppearance()
        setupCalendarAccessibility()
    }
    
    private func setupCalendarLayout() {
        eventCalendar.scrollDirection = .vertical
        eventCalendar.scope = .month
    }
    
    private func setupCalendarAppearance() {
        let appearance = eventCalendar.appearance
        appearance.headerTitleColor = .label
        appearance.weekdayTextColor = .label
        appearance.eventDefaultColor = .systemRed
        appearance.eventSelectionColor = .systemRed
        appearance.todayColor = .systemOrange
        appearance.selectionColor = .systemBlue
    }
    
    private func setupCalendarAccessibility() {
        eventCalendar.accessibilityLabel = "Calendar"
        eventCalendar.accessibilityHint = "Swipe to navigate dates. Double tap to view tasks for a selected date."
    }
    
    private func setupAccessibility() {
        view.accessibilityElements = [
            eventCalendar,
            navigationItem.leftBarButtonItem
        ].compactMap { $0 }
    }
    
    // MARK: - Data Management
    
    private func loadTasks() {
        tasks = taskManager.allTasksSorted(by: .dueDate)
        eventCalendar.reloadData()
    }
    
    private func tasksForDate(_ date: Date) -> [TaskManager.Task] {
        return tasks.filter { task in
            Calendar.current.isDate(task.dueDate, inSameDayAs: date)
        }
    }
    
    // MARK: - Actions
    
    @IBAction private func closeButtonTapped(_ sender: UIBarButtonItem) {
        sender.accessibilityLabel = "Close Calendar"
        sender.accessibilityHint = "Double tap to return to task list."
        dismiss(animated: true)
    }
    
    // MARK: - Private Methods
    
    private func showTasksForSelectedDate(_ tasks: [TaskManager.Task], date: Date) {
        let alert = createTaskAlert(for: tasks, date: date)
        present(alert, animated: true)
    }
    
    private func createTaskAlert(for tasks: [TaskManager.Task], date: Date) -> UIAlertController {
        let title = "Tasks on \(dateFormatter.string(from: date))"
        let message = createTaskMessage(for: tasks)
        
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .actionSheet
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        // Accessibility
        alert.accessibilityLabel = "Tasks for Selected Date"
        alert.accessibilityValue = message
        
        return alert
    }
    
    private func createTaskMessage(for tasks: [TaskManager.Task]) -> String {
        guard !tasks.isEmpty else {
            return "No tasks scheduled for this date"
        }
        
        return tasks
            .map { createTaskDescription(for: $0) }
            .joined(separator: "\n")
    }
    
    private func createTaskDescription(for task: TaskManager.Task) -> String {
        let completionStatus = task.isComplete ? "completed" : "not completed"
        return "\(task.title), \(completionStatus), \(task.priority.title) priority"
    }
    
    private func colorForPriority(_ priority: TaskManager.Priority) -> UIColor {
        switch priority {
        case .high: return .systemRed
        case .medium: return .systemOrange
        case .low: return .systemGreen
        }
    }
    
    private func updateCalendarAccessibility(for date: Date) {
        let dateString = dateFormatter.string(from: date)
        eventCalendar.accessibilityValue = "Selected date: \(dateString)"
        UIAccessibility.post(notification: .announcement, argument: "Selected date: \(dateString)")
    }
}

// MARK: - FSCalendarDataSource

extension CalendarViewController: FSCalendarDataSource {
    func calendar(_ calendar: FSCalendar, numberOfEventsFor date: Date) -> Int {
        return tasksForDate(date).count
    }
}

// MARK: - FSCalendarDelegate

extension CalendarViewController: FSCalendarDelegate {
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        let tasksOnDate = tasksForDate(date)
        showTasksForSelectedDate(tasksOnDate, date: date)
        updateCalendarAccessibility(for: date)
    }
    
    func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, eventDefaultColorsFor date: Date) -> [UIColor]? {
        let tasksOnDate = tasksForDate(date)
        return tasksOnDate.map { colorForPriority($0.priority) }
    }
}
