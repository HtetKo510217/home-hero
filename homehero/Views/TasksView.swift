//
//  TasksView.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import SwiftUI

struct Task: Identifiable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    var dueDate: Date?
    var priority: TaskPriority
    var category: String
    
    init(id: UUID = UUID(), title: String, isCompleted: Bool, dueDate: Date? = nil, priority: TaskPriority, category: String) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.dueDate = dueDate
        self.priority = priority
        self.category = category
    }
}

enum TaskPriority: String, CaseIterable, Identifiable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    
    var id: String { self.rawValue }
    
    var color: Color {
        switch self {
        case .high:
            return .red
        case .medium:
            return .orange
        case .low:
            return .blue
        }
    }
}

struct TasksView: View {
    @State private var tasks = [
        Task(title: "Buy groceries", isCompleted: false, dueDate: Date().addingTimeInterval(86400), priority: .medium, category: "Shopping"),
        Task(title: "Clean kitchen", isCompleted: false, dueDate: Date().addingTimeInterval(172800), priority: .low, category: "Home"),
        Task(title: "Pay utility bills", isCompleted: true, dueDate: Date().addingTimeInterval(-86400), priority: .high, category: "Finance"),
        Task(title: "Morning workout", isCompleted: true, dueDate: nil, priority: .medium, category: "Health"),
        Task(title: "Fix leaky faucet", isCompleted: false, dueDate: Date().addingTimeInterval(259200), priority: .high, category: "Home"),
        Task(title: "Call plumber", isCompleted: false, dueDate: Date().addingTimeInterval(86400), priority: .high, category: "Home"),
        Task(title: "Order birthday gift", isCompleted: false, dueDate: Date().addingTimeInterval(432000), priority: .medium, category: "Personal")
    ]
    
    @State private var showingAddTask = false
    @State private var showingEditTask = false
    @State private var taskToEdit: Task? = nil
    @State private var taskToDelete: Task? = nil
    @State private var showingDeleteAlert = false
    @State private var showCompletedTasks = false
    @State private var searchText = ""
    @State private var selectedFilter: String? = nil
    
    let filters = ["All", "Home", "Shopping", "Finance", "Health", "Personal"]
    
    var filteredTasks: [Task] {
        var filtered = tasks
        
        // Filter by completion status
        filtered = filtered.filter { $0.isCompleted == showCompletedTasks }
        
        // Filter by category
        if let filter = selectedFilter, filter != "All" {
            filtered = filtered.filter { $0.category == filter }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.title.lowercased().contains(searchText.lowercased()) }
        }
        
        // Sort by priority (if not completed) and then by due date
        return filtered.sorted { (task1, task2) -> Bool in
            if !showCompletedTasks {
                if task1.priority.rawValue != task2.priority.rawValue {
                    return task1.priority.rawValue < task2.priority.rawValue
                }
            }
            
            if let date1 = task1.dueDate, let date2 = task2.dueDate {
                return date1 < date2
            } else if task1.dueDate != nil {
                return true
            } else if task2.dueDate != nil {
                return false
            }
            
            return task1.title < task2.title
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                searchBar
                
                // Filter Tabs
                filterTabs
                
                // Task Toggle
                taskToggle
                
                // Tasks List
                List {
                    ForEach(filteredTasks) { task in
                        taskRow(task: task)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    taskToDelete = task
                                    showingDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    taskToEdit = task
                                    showingEditTask = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                            .contextMenu {
                                Button {
                                    taskToEdit = task
                                    showingEditTask = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                
                                Button(role: .destructive) {
                                    taskToDelete = task
                                    showingDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                    .onDelete(perform: deleteTasks)
                }
                .listStyle(InsetGroupedListStyle())
            }
            .navigationTitle("Tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddTask = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        // For testing the edit form
                        if let firstTask = tasks.first {
                            taskToEdit = firstTask
                            showingEditTask = true
                        }
                    }) {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView(isPresented: $showingAddTask, onSave: { newTask in
                    tasks.append(newTask)
                })
            }
            .sheet(isPresented: $showingEditTask) {
                if let task = taskToEdit {
                    EditTaskView(isPresented: $showingEditTask, task: task, onSave: { updatedTask in
                        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                            // Update the existing task's properties while keeping the same ID
                            tasks[index].title = updatedTask.title
                            tasks[index].isCompleted = updatedTask.isCompleted
                            tasks[index].dueDate = updatedTask.dueDate
                            tasks[index].priority = updatedTask.priority
                            tasks[index].category = updatedTask.category
                            HapticManager.shared.impact(style: .medium)
                        }
                    })
                }
            }
            .alert("Delete Task", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let task = taskToDelete,
                       let index = tasks.firstIndex(where: { $0.id == task.id }) {
                        tasks.remove(at: index)
                        HapticManager.shared.notification(type: .success)
                    }
                }
            } message: {
                if let task = taskToDelete {
                    Text("Are you sure you want to delete '\(task.title)'?")
                } else {
                    Text("Are you sure you want to delete this task?")
                }
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search tasks...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    // MARK: - Filter Tabs
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(filters, id: \.self) { filter in
                    Button(action: {
                        selectedFilter = filter == "All" ? nil : filter
                    }) {
                        Text(filter)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedFilter == filter || (filter == "All" && selectedFilter == nil) ? 
                                          Color.blue : Color(.systemGray6))
                            )
                            .foregroundColor(selectedFilter == filter || (filter == "All" && selectedFilter == nil) ? 
                                            .white : .primary)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }
    
    // MARK: - Task Toggle
    private var taskToggle: some View {
        HStack {
            Button(action: {
                showCompletedTasks = false
            }) {
                Text("Active")
                    .font(.headline)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(!showCompletedTasks ? Color.blue : Color.clear)
                    )
                    .foregroundColor(!showCompletedTasks ? .white : .primary)
            }
            
            Button(action: {
                showCompletedTasks = true
            }) {
                Text("Completed")
                    .font(.headline)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(showCompletedTasks ? Color.blue : Color.clear)
                    )
                    .foregroundColor(showCompletedTasks ? .white : .primary)
            }
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 5)
    }
    
    // MARK: - Task Row
    private func taskRow(task: Task) -> some View {
        HStack {
            Button(action: {
                toggleTaskCompletion(task)
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.isCompleted ? .green : task.priority.color)
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                
                HStack {
                    Text(task.category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(.systemGray5))
                        )
                    
                    if let dueDate = task.dueDate {
                        Text(dueDate, style: .date)
                            .font(.caption)
                            .foregroundColor(isDueSoon(dueDate) && !task.isCompleted ? .red : .secondary)
                    }
                }
            }
            
            Spacer()
            
            Circle()
                .fill(task.priority.color)
                .frame(width: 12, height: 12)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Helper Functions
    private func toggleTaskCompletion(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
        }
    }
    
    private func deleteTasks(at offsets: IndexSet) {
        let tasksToDelete = offsets.map { filteredTasks[$0] }
        tasks.removeAll(where: { task in
            tasksToDelete.contains(where: { $0.id == task.id })
        })
    }
    
    private func isDueSoon(_ date: Date) -> Bool {
        return date < Date().addingTimeInterval(86400) // 24 hours
    }
}

// MARK: - Add Task View
struct AddTaskView: View {
    @Binding var isPresented: Bool
    var onSave: (Task) -> Void
    
    @State private var title = ""
    @State private var dueDate = Date().addingTimeInterval(86400)
    @State private var hasDueDate = true
    @State private var priority: TaskPriority = .medium
    @State private var category = "Home"
    
    let categories = ["Home", "Shopping", "Finance", "Health", "Personal", "Work"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { priority in
                            HStack {
                                Circle()
                                    .fill(priority.color)
                                    .frame(width: 12, height: 12)
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                    
                    Toggle("Has Due Date", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date])
                    }
                }
            }
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let newTask = Task(
                            title: title,
                            isCompleted: false,
                            dueDate: hasDueDate ? dueDate : nil,
                            priority: priority,
                            category: category
                        )
                        onSave(newTask)
                        isPresented = false
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Task View
struct EditTaskView: View {
    @Binding var isPresented: Bool
    let task: Task
    var onSave: (Task) -> Void
    
    @State private var title: String
    @State private var dueDate: Date
    @State private var hasDueDate: Bool
    @State private var priority: TaskPriority
    @State private var category: String
    @State private var isCompleted: Bool
    
    let categories = ["Home", "Shopping", "Finance", "Health", "Personal", "Work"]
    
    init(isPresented: Binding<Bool>, task: Task, onSave: @escaping (Task) -> Void) {
        self._isPresented = isPresented
        self.task = task
        self.onSave = onSave
        
        // Initialize state variables with the task's values
        self._title = State(initialValue: task.title)
        self._dueDate = State(initialValue: task.dueDate ?? Date().addingTimeInterval(86400))
        self._hasDueDate = State(initialValue: task.dueDate != nil)
        self._priority = State(initialValue: task.priority)
        self._category = State(initialValue: task.category)
        self._isCompleted = State(initialValue: task.isCompleted)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Title", text: $title)
                    
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { priority in
                            HStack {
                                Circle()
                                    .fill(priority.color)
                                    .frame(width: 12, height: 12)
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                    
                    Toggle("Completed", isOn: $isCompleted)
                    
                    Toggle("Has Due Date", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date])
                    }
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let updatedTask = Task(
                            title: title,
                            isCompleted: isCompleted,
                            dueDate: hasDueDate ? dueDate : nil,
                            priority: priority,
                            category: category
                        )
                        onSave(updatedTask)
                        isPresented = false
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

#Preview {
    TasksView()
}
