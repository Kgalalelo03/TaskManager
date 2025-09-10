import UIKit

final class AddTaskViewController: UIViewController {
    
    // MARK: - IBOutlets
    
    @IBOutlet private weak var taskTitle: UITextField!
    @IBOutlet private weak var taskDescription: UITextView!
    @IBOutlet private weak var dueDatePicker: UIDatePicker!
    @IBOutlet private weak var addPriorityLevel: UIPickerView!
    
    // MARK: - Properties
    
    private let taskManager = TaskManager.shared
    var onTaskAdded: (() -> Void)?
    private var selectedPriority: TaskManager.Priority = .medium
    
    // MARK: - Constants
    
    private struct Constants {
        static let placeholderText = "Enter task description"
        static let taskTitlePlaceholder = "Task Title"
        static let cornerRadius: CGFloat = 8
        static let borderWidth: CGFloat = 1
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    // MARK: - Setup Methods
    
    private func setupView() {
        setupNavigationBar()
        setupTaskTitle()
        setupTaskDescription()
        setupDatePicker()
        setupPriorityPicker()
        setupKeyboardDismissal()
        setupAccessibility()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.tintColor = .systemBlue
        navigationItem.title = "Add Task"
    }
    
    private func setupTaskTitle() {
        taskTitle.placeholder = Constants.taskTitlePlaceholder
        taskTitle.font = .preferredFont(forTextStyle: .title2)
        taskTitle.borderStyle = .roundedRect
        taskTitle.delegate = self
    }
    
    private func setupTaskDescription() {
        taskDescription.font = .preferredFont(forTextStyle: .body)
        taskDescription.text = Constants.placeholderText
        taskDescription.textColor = .lightGray
        taskDescription.layer.borderColor = UIColor.systemGray4.cgColor
        taskDescription.layer.borderWidth = Constants.borderWidth
        taskDescription.layer.cornerRadius = Constants.cornerRadius
        taskDescription.delegate = self
    }
    
    private func setupDatePicker() {
        dueDatePicker.preferredDatePickerStyle = .compact
        dueDatePicker.datePickerMode = .dateAndTime
        dueDatePicker.tintColor = .systemBlue
        dueDatePicker.minimumDate = Date()
    }
    
    private func setupPriorityPicker() {
        addPriorityLevel.delegate = self
        addPriorityLevel.dataSource = self
        addPriorityLevel.tintColor = .systemBlue
        addPriorityLevel.selectRow(TaskManager.Priority.medium.rawValue, inComponent: 0, animated: false)
    }
    
    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupAccessibility() {
        setupNavigationAccessibility()
        setupFieldAccessibility()
        setupAccessibilityOrder()
    }
    
    private func setupNavigationAccessibility() {
        navigationItem.accessibilityLabel = "Add Task"
        navigationItem.leftBarButtonItem?.accessibilityLabel = "Cancel"
        navigationItem.leftBarButtonItem?.accessibilityHint = "Double tap to cancel adding the task."
        navigationItem.rightBarButtonItem?.accessibilityLabel = "Add Task"
        navigationItem.rightBarButtonItem?.accessibilityHint = "Double tap to add the task."
    }
    
    private func setupFieldAccessibility() {
        taskTitle.accessibilityLabel = "Task Title"
        taskTitle.accessibilityHint = "Enter the title of the task."
        
        taskDescription.accessibilityLabel = "Task Description"
        taskDescription.accessibilityHint = "Enter a description for the task."
        
        dueDatePicker.accessibilityLabel = "Due Date"
        dueDatePicker.accessibilityHint = "Select the due date and time for the task."
        
        addPriorityLevel.accessibilityLabel = "Priority"
        addPriorityLevel.accessibilityHint = "Select task priority: High, Medium, or Low."
    }
    
    private func setupAccessibilityOrder() {
        view.accessibilityElements = [
            taskTitle,
            taskDescription,
            dueDatePicker,
            addPriorityLevel,
            navigationItem.leftBarButtonItem,
            navigationItem.rightBarButtonItem
        ].compactMap { $0 }
    }
    
    // MARK: - Actions
    
    @IBAction private func addTask(_ sender: UIButton) {
        guard validateInput() else { return }
        
        let taskData = extractTaskData()
        
        taskManager.addTask(
            title: taskData.title,
            description: taskData.description,
            dueDate: taskData.dueDate,
            priority: taskData.priority
        )
        
        handleTaskAdded(title: taskData.title)
    }
    
    @IBAction private func cancelButton(_ sender: UIButton) {
        dismiss(animated: true) {
            UIAccessibility.post(notification: .announcement, argument: "Add task cancelled.")
        }
    }
    
    // MARK: - Private Methods
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
        UIAccessibility.post(notification: .announcement, argument: "Keyboard dismissed.")
    }
    
    private func validateInput() -> Bool {
        guard let title = taskTitle.text, !title.isEmpty else {
            showAlert(message: "Please enter a task title.")
            return false
        }
        return true
    }
    
    private func extractTaskData() -> (title: String, description: String, dueDate: Date, priority: TaskManager.Priority) {
        let title = taskTitle.text ?? ""
        let description = isPlaceholderText(taskDescription.text) ? "" : (taskDescription.text ?? "")
        let dueDate = dueDatePicker.date
        let priority = selectedPriority
        
        return (title, description, dueDate, priority)
    }
    
    private func handleTaskAdded(title: String) {
        onTaskAdded?()
        dismiss(animated: true) {
            UIAccessibility.post(notification: .announcement, argument: "Task \(title) added.")
        }
    }
    
    private func isPlaceholderText(_ text: String?) -> Bool {
        return text == Constants.placeholderText
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default)
        
        alert.addAction(okAction)
        
        // Accessibility
        alert.accessibilityLabel = "Error Alert"
        alert.accessibilityValue = message
        okAction.accessibilityHint = "Double tap to dismiss."
        
        present(alert, animated: true)
    }
    
    private func updatePriorityAccessibility() {
        addPriorityLevel.accessibilityValue = selectedPriority.title
        UIAccessibility.post(notification: .announcement, argument: "Priority set to \(selectedPriority.title)")
    }
    
    private func colorForPriority(_ priority: TaskManager.Priority) -> UIColor {
        switch priority {
        case .high: return .systemRed
        case .medium: return .systemOrange
        case .low: return .systemGreen
        }
    }
}

// MARK: - UIPickerViewDataSource

extension AddTaskViewController: UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return TaskManager.Priority.allCases.count
    }
}

// MARK: - UIPickerViewDelegate

extension AddTaskViewController: UIPickerViewDelegate {
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return TaskManager.Priority(rawValue: row)?.title
    }
    
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        guard let priority = TaskManager.Priority(rawValue: row) else { return nil }
        
        return NSAttributedString(
            string: priority.title,
            attributes: [.foregroundColor: colorForPriority(priority)]
        )
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedPriority = TaskManager.Priority(rawValue: row) ?? .medium
        updatePriorityAccessibility()
    }
}

// MARK: - UITextFieldDelegate

extension AddTaskViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        taskDescription.becomeFirstResponder()
        UIAccessibility.post(notification: .announcement, argument: "Moved to task description field.")
        return true
    }
}

// MARK: - UITextViewDelegate

extension AddTaskViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if isPlaceholderText(textView.text) {
            textView.text = ""
            textView.textColor = .label
        }
        textView.accessibilityValue = textView.text.isEmpty ? "Empty" : textView.text
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = Constants.placeholderText
            textView.textColor = .lightGray
        }
        textView.accessibilityValue = isPlaceholderText(textView.text) ? "Empty" : textView.text
    }
}
