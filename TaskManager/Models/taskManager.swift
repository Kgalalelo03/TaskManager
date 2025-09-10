import Foundation

final class TaskManager {
    
    static let shared = TaskManager()
    
    // MARK: - Types
    
    enum Priority: Int, Codable, CaseIterable {
        case low = 0
        case medium = 1
        case high = 2
        
        var title: String {
            switch self {
            case .low: return "Low"
            case .medium: return "Medium"
            case .high: return "High"
            }
        }
    }
    
    enum FilterType {
        case dueDate
        case priority
        case completed
        case incomplete
    }
    
    struct Task: Codable {
        var title: String
        var description: String
        var dueDate: Date
        var isComplete: Bool
        var priority: Priority
        
        init(title: String, description: String, dueDate: Date, isComplete: Bool = false, priority: Priority = .medium) {
            self.title = title
            self.description = description
            self.dueDate = dueDate
            self.isComplete = isComplete
            self.priority = priority
        }
    }
    
    // MARK: - Properties
    
    private var _tasks: [Task] = []
    private let fileManager = FileManager.default
    
    private var tasksFileURL: URL {
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsURL.appendingPathComponent("tasks.json")
    }
    
    // MARK: - Initialization
    
    private init() {
        loadTasks()
    }
    
    // MARK: - Persistence
    
    private func loadTasks() {
        guard fileManager.fileExists(atPath: tasksFileURL.path) else { return }
        
        do {
            let data = try Data(contentsOf: tasksFileURL)
            _tasks = try JSONDecoder().decode([Task].self, from: data)
        } catch {
            print("Error loading tasks: \(error)")
            loadLegacyTasks()
        }
    }
    
    private func loadLegacyTasks() {
        do {
            let data = try Data(contentsOf: tasksFileURL)
            let legacyTasks = try JSONDecoder().decode([LegacyTask].self, from: data)
            _tasks = legacyTasks.map { legacyTask in
                Task(
                    title: legacyTask.title,
                    description: legacyTask.description,
                    dueDate: legacyTask.dueDate,
                    isComplete: legacyTask.isComplete
                )
            }
            saveTasks() // Save in new format
        } catch {
            print("Error loading legacy tasks: \(error)")
        }
    }
    
    private func saveTasks() {
        do {
            let data = try JSONEncoder().encode(_tasks)
            try data.write(to: tasksFileURL, options: [.atomic])
        } catch {
            print("Error saving tasks: \(error)")
        }
    }
    
    // MARK: - Public Interface
    
    var tasks: [Task] {
        return _tasks
    }
    
    func task(at index: Int) -> Task? {
        guard isValidIndex(index) else { return nil }
        return _tasks[index]
    }
    
    func addTask(title: String, description: String, dueDate: Date, isComplete: Bool = false, priority: Priority = .medium) {
        let newTask = Task(
            title: title,
            description: description,
            dueDate: dueDate,
            isComplete: isComplete,
            priority: priority
        )
        _tasks.insert(newTask, at: 0)
        saveTasks()
    }
    
    func updateTask(at index: Int, title: String? = nil, description: String? = nil,
                    dueDate: Date? = nil, isComplete: Bool? = nil, priority: Priority? = nil) {
        guard isValidIndex(index) else { return }
        
        var task = _tasks[index]
        
        if let title = title { task.title = title }
        if let description = description { task.description = description }
        if let dueDate = dueDate { task.dueDate = dueDate }
        if let isComplete = isComplete { task.isComplete = isComplete }
        if let priority = priority { task.priority = priority }
        
        _tasks[index] = task
        saveTasks()
    }
    
    func deleteTasks(at indices: [Int]) {
        let validIndices = indices
            .filter(isValidIndex)
            .sorted(by: >)
        
        for index in validIndices {
            _tasks.remove(at: index)
        }
        
        if !validIndices.isEmpty {
            saveTasks()
        }
    }
    
    func toggleTaskCompletion(at index: Int) {
        guard isValidIndex(index) else { return }
        _tasks[index].isComplete.toggle()
        saveTasks()
    }
    
    func allTasksSorted(by filter: FilterType) -> [Task] {
        switch filter {
        case .dueDate:
            return _tasks.sorted { $0.dueDate < $1.dueDate }
        case .priority:
            return _tasks.sorted { $0.priority.rawValue > $1.priority.rawValue }
        case .completed:
            return _tasks
                .filter { $0.isComplete }
                .sorted { $0.dueDate < $1.dueDate }
        case .incomplete:
            return _tasks
                .filter { !$0.isComplete }
                .sorted { $0.dueDate < $1.dueDate }
        }
    }
    
    // MARK: - Private Helpers
    
    private func isValidIndex(_ index: Int) -> Bool {
        return _tasks.indices.contains(index)
    }
}

// MARK: - Legacy Support

private extension TaskManager {
    struct LegacyTask: Codable {
        let title: String
        let description: String
        let dueDate: Date
        let isComplete: Bool
    }
}
