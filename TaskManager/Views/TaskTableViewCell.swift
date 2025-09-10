import UIKit

final class TaskTableViewCell: UITableViewCell {
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dueDateLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priorityLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = Constants.cornerRadius
        view.layer.shadowColor = UIColor.label.cgColor
        view.layer.shadowOpacity = Constants.shadowOpacity
        view.layer.shadowOffset = Constants.shadowOffset
        view.layer.shadowRadius = Constants.shadowRadius
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Constants
    
    private struct Constants {
        static let cornerRadius: CGFloat = 12
        static let shadowOpacity: Float = 0.1
        static let shadowOffset = CGSize(width: 0, height: 2)
        static let shadowRadius: CGFloat = 4
        static let completedBackgroundAlpha: CGFloat = 0.3
        static let completedBackgroundAlphaDark: CGFloat = 0.1
        
        struct Spacing {
            static let containerHorizontal: CGFloat = 16
            static let containerVertical: CGFloat = 8
            static let labelHorizontal: CGFloat = 16
            static let labelVertical: CGFloat = 12
            static let labelSmallVertical: CGFloat = 8
        }
    }
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    // MARK: - Setup Methods
    
    private func setupCell() {
        setupCellAppearance()
        setupViewHierarchy()
        setupConstraints()
        setupAccessibility()
    }
    
    private func setupCellAppearance() {
        backgroundColor = .clear
        selectionStyle = .none
    }
    
    private func setupViewHierarchy() {
        contentView.addSubview(containerView)
        
        [titleLabel, dueDateLabel, priorityLabel].forEach {
            containerView.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Container constraints
            containerView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Constants.Spacing.containerHorizontal
            ),
            containerView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Constants.Spacing.containerHorizontal
            ),
            containerView.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: Constants.Spacing.containerVertical
            ),
            containerView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -Constants.Spacing.containerVertical
            ),
            
            // Title label constraints
            titleLabel.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor,
                constant: Constants.Spacing.labelHorizontal
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor,
                constant: -Constants.Spacing.labelHorizontal
            ),
            titleLabel.topAnchor.constraint(
                equalTo: containerView.topAnchor,
                constant: Constants.Spacing.labelVertical
            ),
            
            // Due date label constraints
            dueDateLabel.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor,
                constant: Constants.Spacing.labelHorizontal
            ),
            dueDateLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: Constants.Spacing.labelSmallVertical
            ),
            
            // Priority label constraints
            priorityLabel.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor,
                constant: -Constants.Spacing.labelHorizontal
            ),
            priorityLabel.centerYAnchor.constraint(equalTo: dueDateLabel.centerYAnchor),
            priorityLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: dueDateLabel.trailingAnchor,
                constant: Constants.Spacing.labelSmallVertical
            ),
            priorityLabel.bottomAnchor.constraint(
                equalTo: containerView.bottomAnchor,
                constant: -Constants.Spacing.labelVertical
            )
        ])
    }
    
    private func setupAccessibility() {
        configureAccessibilityElements()
        configureAccessibilityTraits()
    }
    
    private func configureAccessibilityElements() {
        isAccessibilityElement = true
        titleLabel.isAccessibilityElement = false
        dueDateLabel.isAccessibilityElement = false
        priorityLabel.isAccessibilityElement = false
        containerView.isAccessibilityElement = false
    }
    
    private func configureAccessibilityTraits() {
        accessibilityTraits = .button
        accessibilityHint = "Double tap to view task details. Swipe up or down for more actions."
    }
    
    // MARK: - Configuration
    
    func configure(with task: TaskManager.Task, dateFormatter: DateFormatter) {
        updateLabels(with: task, dateFormatter: dateFormatter)
        updateAppearance(for: task)
        updateAccessibility(for: task, dateFormatter: dateFormatter)
    }
    
    private func updateLabels(with task: TaskManager.Task, dateFormatter: DateFormatter) {
        titleLabel.text = task.title
        dueDateLabel.text = dateFormatter.string(from: task.dueDate)
        priorityLabel.text = task.priority.title
        priorityLabel.textColor = colorForPriority(task.priority)
    }
    
    private func updateAppearance(for task: TaskManager.Task) {
        containerView.backgroundColor = backgroundColorForTask(task)
    }
    
    private func updateAccessibility(for task: TaskManager.Task, dateFormatter: DateFormatter) {
        let completionStatus = task.isComplete ? "completed" : "not completed"
        let dueDateString = dateFormatter.string(from: task.dueDate)
        
        accessibilityLabel = "\(task.title), due \(dueDateString), \(task.priority.title) priority, \(completionStatus)"
    }
    
    // MARK: - Helper Methods
    
    private func colorForPriority(_ priority: TaskManager.Priority) -> UIColor {
        switch priority {
        case .high: return .systemRed
        case .medium: return .systemOrange
        case .low: return .systemGreen
        }
    }
    
    private func backgroundColorForTask(_ task: TaskManager.Task) -> UIColor {
        guard task.isComplete else {
            return .secondarySystemBackground
        }
        
        return UIColor { traitCollection in
            let alpha = traitCollection.userInterfaceStyle == .dark
                ? Constants.completedBackgroundAlpha
                : Constants.completedBackgroundAlphaDark
            return UIColor.systemGreen.withAlphaComponent(alpha)
        }
    }
}
