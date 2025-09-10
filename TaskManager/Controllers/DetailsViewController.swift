import UIKit

class DetailsViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    
    @IBOutlet weak var containerStackView: UIStackView!
    @IBOutlet weak var taskTitle: UILabel!
    @IBOutlet weak var taskDescription: UILabel!
    @IBOutlet weak var dueDate: UIDatePicker!
    @IBOutlet weak var isComplete: UISwitch!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var priorityPicker: UIPickerView!
    
    var taskIndex: Int?
    private var isEditingMode = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar() // Call to set up navigation bar
        setupView()
        configureView()
        setupTapGestures()
        setupAccessibility()
        
        priorityPicker.delegate = self
        priorityPicker.dataSource = self
        priorityPicker.isUserInteractionEnabled = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureView()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.tintColor = .systemBlue
        navigationItem.title = "Task Details"
        navigationItem.accessibilityLabel = "Task Details"
    }
    
    private func setupView() {
        view.backgroundColor = .systemBackground
        
        containerStackView.layer.cornerRadius = 12
        containerStackView.layer.masksToBounds = false
        containerStackView.layer.shadowColor = UIColor.label.cgColor
        containerStackView.layer.shadowOpacity = 0.1
        containerStackView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerStackView.layer.shadowRadius = 4
        containerStackView.backgroundColor = .secondarySystemBackground
        containerStackView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        containerStackView.isLayoutMarginsRelativeArrangement = true
        
        taskTitle.numberOfLines = 0
        taskTitle.lineBreakMode = .byWordWrapping
        
        taskDescription.font = .preferredFont(forTextStyle: .body)
        taskDescription.numberOfLines = 0
        taskDescription.lineBreakMode = .byWordWrapping
        taskDescription.textColor = .label
        
        dueDate.preferredDatePickerStyle = .compact
        dueDate.tintColor = .systemBlue
        dueDate.isEnabled = false
        
        isComplete.isEnabled = false
        
        editButton.setTitle("Edit", for: .normal)
        
        priorityPicker.tintColor = .systemBlue
    }
    
    private func setupTapGestures() {
        let titleTap = UITapGestureRecognizer(target: self, action: #selector(showEditPopup))
        taskTitle.isUserInteractionEnabled = true
        taskTitle.addGestureRecognizer(titleTap)
        
        let descriptionTap = UITapGestureRecognizer(target: self, action: #selector(showEditPopup))
        taskDescription.isUserInteractionEnabled = true
        taskDescription.addGestureRecognizer(descriptionTap)
    }
    
    private func setupAccessibility() {
        taskTitle.accessibilityLabel = "Task Title"
        taskTitle.accessibilityHint = isEditingMode ? "Double tap to edit title." : nil
        taskDescription.accessibilityLabel = "Task Description"
        taskDescription.accessibilityHint = isEditingMode ? "Double tap to edit description." : nil
        dueDate.accessibilityLabel = "Due Date"
        dueDate.accessibilityHint = isEditingMode ? "Select a due date and time." : nil
        isComplete.accessibilityLabel = "Completion Status"
        isComplete.accessibilityHint = isEditingMode ? "Toggle to mark task as completed or not." : nil
        editButton.accessibilityLabel = isEditingMode ? "Done Editing" : "Edit Task"
        editButton.accessibilityHint = isEditingMode ? "Double tap to save changes." : "Double tap to start editing task."
        priorityPicker.accessibilityLabel = "Priority"
        priorityPicker.accessibilityHint = isEditingMode ? "Select task priority: High, Medium, or Low." : nil
        
        view.accessibilityElements = [taskTitle, taskDescription, dueDate, isComplete, priorityPicker, editButton].compactMap { $0 }
    }
    
    private func configureView() {
        guard let index = taskIndex, let task = TaskManager.shared.task(at: index) else { return }
        
        taskTitle.text = task.title
        taskDescription.text = task.description.isEmpty ? "No description" : task.description
        dueDate.date = task.dueDate
        isComplete.isOn = task.isComplete
        
        priorityPicker.selectRow(task.priority.rawValue, inComponent: 0, animated: false)
        
        // Update accessibility values
        taskTitle.accessibilityValue = task.title
        taskDescription.accessibilityValue = task.description.isEmpty ? "No description" : task.description
        dueDate.accessibilityValue = DateFormatter.localizedString(from: task.dueDate, dateStyle: .medium, timeStyle: .short)
        isComplete.accessibilityValue = task.isComplete ? "Completed" : "Not completed"
        priorityPicker.accessibilityValue = task.priority.title
    }
    
    // MARK: - Picker View Methods
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return TaskManager.Priority.allCases.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return TaskManager.Priority(rawValue: row)?.title
    }
    
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        guard let priority = TaskManager.Priority(rawValue: row) else { return nil }
        
        let color: UIColor
        switch priority {
        case .high: color = .systemRed
        case .medium: color = .systemOrange
        case .low: color = .systemGreen
        }
        
        return NSAttributedString(
            string: priority.title,
            attributes: [.foregroundColor: color]
        )
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard let priority = TaskManager.Priority(rawValue: row),
              let index = taskIndex else { return }
        
        TaskManager.shared.updateTask(at: index, priority: priority)
        pickerView.accessibilityValue = priority.title
        UIAccessibility.post(notification: .announcement, argument: "Priority set to \(priority.title)")
    }
    
    @IBAction func editTask(_ sender: UIButton) {
        toggleEditMode()
    }
    
    @objc func toggleEditMode() {
        isEditingMode.toggle()
        
        dueDate.isEnabled = isEditingMode
        isComplete.isEnabled = isEditingMode
        priorityPicker.isUserInteractionEnabled = isEditingMode
        editButton.setTitle(isEditingMode ? "Done" : "Edit", for: .normal)
        
        // Update accessibility
        editButton.accessibilityLabel = isEditingMode ? "Done Editing" : "Edit Task"
        editButton.accessibilityHint = isEditingMode ? "Double tap to save changes." : "Double tap to start editing task."
        taskTitle.accessibilityHint = isEditingMode ? "Double tap to edit title." : nil
        taskDescription.accessibilityHint = isEditingMode ? "Double tap to edit description." : nil
        dueDate.accessibilityHint = isEditingMode ? "Select a due date and time." : nil
        isComplete.accessibilityHint = isEditingMode ? "Toggle to mark task as completed or not." : nil
        priorityPicker.accessibilityHint = isEditingMode ? "Select task priority: High, Medium, or Low." : nil
        
        if !isEditingMode {
            // Save changes when exiting edit mode
            if let index = taskIndex {
                TaskManager.shared.updateTask(at: index,
                                     dueDate: dueDate.date,
                                     isComplete: isComplete.isOn)
                configureView() // Update accessibility values
                UIAccessibility.post(notification: .announcement, argument: "Task updated.")
            }
        }
        
        priorityPicker.reloadAllComponents()
        UIAccessibility.post(notification: .layoutChanged, argument: nil)
    }
    
    @objc func showEditPopup() {
        guard isEditingMode, let index = taskIndex, let task = TaskManager.shared.task(at: index) else { return }
        
        let alert = UIAlertController(title: "Edit Task", message: nil, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Task Title"
            textField.text = task.title
            textField.font = .preferredFont(forTextStyle: .title2)
            textField.accessibilityLabel = "Edit Task Title"
        }
        
        alert.addTextField { textField in
            textField.placeholder = "Task Description"
            textField.text = task.description
            textField.font = .preferredFont(forTextStyle: .body)
            textField.accessibilityLabel = "Edit Task Description"
        }
        
        let saveAction = UIAlertAction(title: "Save", style: .default) { _ in
            guard let title = alert.textFields?.first?.text,
                  let description = alert.textFields?.last?.text,
                  let index = self.taskIndex else { return }
            
            TaskManager.shared.updateTask(at: index, title: title, description: description)
            self.configureView()
            UIAccessibility.post(notification: .announcement, argument: "Task updated.")
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        alert.addAction(saveAction)
        alert.addAction(cancelAction)
        
        // Accessibility
        alert.accessibilityLabel = "Edit Task Dialog"
        saveAction.accessibilityHint = "Double tap to save changes to task title and description."
        cancelAction.accessibilityHint = "Double tap to cancel editing."
        
        present(alert, animated: true)
    }
}
