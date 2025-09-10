import UIKit

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    private var selectedIndices: Set<Int> = []
    private var isSelectionMode: Bool = false
    private var currentFilter: TaskManager.FilterType = .dueDate
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
    
    @IBOutlet weak var taskList: UITableView!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var filterSegmentedControl: UISegmentedControl!
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupNavigationBar()
        setupDeleteButton()
        setupFilterControl()
        setupAccessibility()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        taskList.reloadData()
    }
    
    // MARK: - Setup Methods
    
    private func setupTableView() {
        taskList.delegate = self
        taskList.dataSource = self
        taskList.register(TaskTableViewCell.self, forCellReuseIdentifier: "TaskCell")
        taskList.separatorStyle = .none
        taskList.backgroundColor = .systemBackground
        taskList.rowHeight = UITableView.automaticDimension
        taskList.estimatedRowHeight = 80
        taskList.allowsMultipleSelection = true
        
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        taskList.addGestureRecognizer(longPressGesture)
        
        // Accessibility
        taskList.accessibilityLabel = "Task List"
        taskList.accessibilityHint = "Lists all tasks. Swipe right or left to navigate tasks, double tap to select."
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.tintColor = .systemBlue
        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addTask(_:)))
        addButton.tintColor = .systemBlue
        navigationItem.rightBarButtonItem = addButton
        
        // Accessibility
        addButton.accessibilityLabel = "Add Task"
        addButton.accessibilityHint = "Double tap to open the add task screen."
        navigationItem.title = "Task Manager"
        navigationItem.accessibilityLabel = "Task Manager"
        navigationItem.largeTitleDisplayMode = .never
    }
    
    private func setupDeleteButton() {
        deleteButton.isHidden = true
        deleteButton.setTitleColor(.systemRed, for: .normal)
        deleteButton.layer.cornerRadius = 8
        deleteButton.backgroundColor = UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor.systemRed.withAlphaComponent(0.3) : UIColor.systemRed.withAlphaComponent(0.1)
        }
        
        // Accessibility
        deleteButton.accessibilityLabel = "Delete Selected Tasks"
        deleteButton.accessibilityHint = "Double tap to delete selected tasks or cancel selection mode."
    }
    
    private func setupFilterControl() {
        filterSegmentedControl.removeAllSegments()
        filterSegmentedControl.insertSegment(withTitle: "Due Date", at: 0, animated: false)
        filterSegmentedControl.insertSegment(withTitle: "Priority", at: 1, animated: false)
        filterSegmentedControl.insertSegment(withTitle: "Completed", at: 2, animated: false)
        filterSegmentedControl.insertSegment(withTitle: "Incomplete", at: 3, animated: false)
        filterSegmentedControl.selectedSegmentIndex = 0
        filterSegmentedControl.addTarget(self, action: #selector(filterChanged(_:)), for: .valueChanged)
        
        // Accessibility
        filterSegmentedControl.accessibilityLabel = "Filter Tasks"
        filterSegmentedControl.accessibilityHint = "Double tap to select a filter for tasks: Due Date, Priority, Completed, or Incomplete."
    }
    
    private func setupAccessibility() {
        // Define navigation order for VoiceOver
        view.accessibilityElements = [filterSegmentedControl, taskList, deleteButton].compactMap { $0 }
    }
    
    // MARK: - Action Methods
    
    @IBAction func deleteButton(_ sender: UIButton) {
        guard !selectedIndices.isEmpty else {
            resetTableViewAfterDeleteMode()
            return
        }
        
        let alert = UIAlertController(
            title: "Delete Tasks",
            message: "Are you sure you want to delete \(selectedIndices.count) task(s)?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: { _ in
            TaskManager.shared.deleteTasks(at: Array(self.selectedIndices))
            self.resetTableViewAfterDeleteMode()
        }))
        
        // Accessibility
        alert.accessibilityLabel = "Delete Tasks Confirmation"
        present(alert, animated: true)
    }
    
    @IBAction func ViewCalendar(_ sender: UIButton) {
        if let calendarVC = storyboard?.instantiateViewController(withIdentifier: "CalendarViewController") as? CalendarViewController {
            // Accessibility
            sender.accessibilityLabel = "View Calendar"
            sender.accessibilityHint = "Double tap to view tasks on a calendar."
            navigationController?.pushViewController(calendarVC, animated: true)
        }
    }
    
    @IBAction func addTask(_ sender: UIBarButtonItem) {
        guard !isSelectionMode else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let addTaskVC = storyboard.instantiateViewController(withIdentifier: "AddTaskViewController") as? AddTaskViewController {
            addTaskVC.onTaskAdded = { [weak self] in
                self?.taskList.reloadData()
            }
            let navController = UINavigationController(rootViewController: addTaskVC)
            navController.modalPresentationStyle = .formSheet
            present(navController, animated: true, completion: nil)
        }
    }
    
    @objc private func filterChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0:
            currentFilter = .dueDate
        case 1:
            currentFilter = .priority
        case 2:
            currentFilter = .completed
        case 3:
            currentFilter = .incomplete
        default:
            currentFilter = .dueDate
        }
        resetTableViewAfterDeleteMode()
    }
    
    // MARK: - Helper Methods
    
    private var displayedTasks: [TaskManager.Task] {
        return TaskManager.shared.allTasksSorted(by: currentFilter)
    }
    
    private func updateUIForSelectionMode() {
        deleteButton.isHidden = !isSelectionMode
        navigationItem.rightBarButtonItem?.isEnabled = !isSelectionMode
        filterSegmentedControl.isEnabled = !isSelectionMode
        
        if isSelectionMode {
            deleteButton.setTitle(selectedIndices.isEmpty ? "Cancel" : "Delete (\(selectedIndices.count))", for: .normal)
            deleteButton.accessibilityLabel = selectedIndices.isEmpty ? "Cancel Selection" : "Delete \(selectedIndices.count) Selected Tasks"
        } else {
            deleteButton.accessibilityLabel = "Delete Selected Tasks"
        }
        UIAccessibility.post(notification: .layoutChanged, argument: nil)
    }
    
    private func resetTableViewAfterDeleteMode() {
        isSelectionMode = false
        selectedIndices.removeAll()
        updateUIForSelectionMode()
        // Explicitly deselect all rows and restore visual state
        if let selectedRows = taskList.indexPathsForSelectedRows {
            for indexPath in selectedRows {
                taskList.deselectRow(at: indexPath, animated: true)
                if let cell = taskList.cellForRow(at: indexPath) {
                    cell.accessoryType = .none
                    cell.contentView.alpha = 1.0
                }
            }
        }
        taskList.reloadData()
        UIAccessibility.post(notification: .layoutChanged, argument: taskList)
    }
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let point = gesture.location(in: taskList)
        if let indexPath = taskList.indexPathForRow(at: point) {
            // Map displayed index to original index
            if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                $0.title == displayedTasks[indexPath.row].title &&
                $0.dueDate == displayedTasks[indexPath.row].dueDate
            }) {
                isSelectionMode = true
                selectedIndices.insert(originalIndex)
                taskList.selectRow(at: indexPath, animated: true, scrollPosition: .none)
                updateUIForSelectionMode()
                taskList.reloadData()
                UIAccessibility.post(notification: .announcement, argument: "Entered selection mode. Task selected.")
            }
        }
    }
    
    // MARK: - UITableViewDataSource
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayedTasks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath) as! TaskTableViewCell
        let task = displayedTasks[indexPath.row]
        cell.configure(with: task, dateFormatter: dateFormatter)
        
        if isSelectionMode {
            // Map displayed index to original index
            if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                $0.title == task.title &&
                $0.dueDate == task.dueDate
            }) {
                cell.accessoryType = selectedIndices.contains(originalIndex) ? .checkmark : .none
                cell.contentView.alpha = selectedIndices.contains(originalIndex) ? 1.0 : 0.6
                cell.accessibilityTraits = selectedIndices.contains(originalIndex) ? [.button, .selected] : [.button]
            }
        } else {
            cell.accessoryType = .none
            cell.contentView.alpha = 1.0
            cell.accessibilityTraits = .button
        }
        
        return cell
    }
    
    // MARK: - UITableViewDelegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isSelectionMode {
            // Map displayed index to original index
            if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                $0.title == displayedTasks[indexPath.row].title &&
                $0.dueDate == displayedTasks[indexPath.row].dueDate
            }) {
                if selectedIndices.contains(originalIndex) {
                    selectedIndices.remove(originalIndex)
                    tableView.deselectRow(at: indexPath, animated: true)
                    UIAccessibility.post(notification: .announcement, argument: "Task deselected.")
                } else {
                    selectedIndices.insert(originalIndex)
                    UIAccessibility.post(notification: .announcement, argument: "Task selected.")
                }
                
                if selectedIndices.isEmpty {
                    isSelectionMode = false
                }
                
                updateUIForSelectionMode()
                tableView.reloadRows(at: [indexPath], with: .none)
            }
        } else {
            tableView.deselectRow(at: indexPath, animated: true)
            
            UIView.animate(withDuration: 0.1, animations: {
                tableView.cellForRow(at: indexPath)?.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
            }, completion: { _ in
                UIView.animate(withDuration: 0.1) {
                    tableView.cellForRow(at: indexPath)?.transform = .identity
                }
                
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                if let detailsVC = storyboard.instantiateViewController(withIdentifier: "DetailsViewController") as? DetailsViewController {
                    // Map displayed index to original index
                    if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                        $0.title == self.displayedTasks[indexPath.row].title &&
                        $0.dueDate == self.displayedTasks[indexPath.row].dueDate
                    }) {
                        detailsVC.taskIndex = originalIndex
                        self.navigationController?.pushViewController(detailsVC, animated: true)
                        UIAccessibility.post(notification: .screenChanged, argument: "Task Details")
                    }
                }
            })
        }
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        if isSelectionMode {
            // Map displayed index to original index
            if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                $0.title == displayedTasks[indexPath.row].title &&
                $0.dueDate == displayedTasks[indexPath.row].dueDate
            }) {
                selectedIndices.remove(originalIndex)
                
                if selectedIndices.isEmpty {
                    isSelectionMode = false
                }
                
                updateUIForSelectionMode()
                tableView.reloadRows(at: [indexPath], with: .none)
                UIAccessibility.post(notification: .announcement, argument: "Task deselected.")
            }
        }
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] (_, _, completion) in
            // Map displayed index to original index
            if let originalIndex = TaskManager.shared.tasks.firstIndex(where: {
                $0.title == self?.displayedTasks[indexPath.row].title &&
                $0.dueDate == self?.displayedTasks[indexPath.row].dueDate
            }) {
                TaskManager.shared.deleteTasks(at: [originalIndex])
                // Clear selection mode if deleting
                self?.isSelectionMode = false
                self?.selectedIndices.removeAll()
                self?.updateUIForSelectionMode()
                tableView.reloadData()
                UIAccessibility.post(notification: .announcement, argument: "Task deleted.")
            }
            completion(true)
        }
        
        // Accessibility
        deleteAction.accessibilityValue = "Delete Task"
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
