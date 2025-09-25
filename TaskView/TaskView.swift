import SwiftUI
import CoreData

struct TasksView: View {
    @Environment(\.managedObjectContext) private var viewContext
        @EnvironmentObject var undoManager: UndoManager // Get access to the undo manager

        @FetchRequest(
            sortDescriptors: [
                NSSortDescriptor(keyPath: \TaskItem.isCompleted, ascending: true),
                NSSortDescriptor(keyPath: \TaskItem.priority, ascending: false),
                NSSortDescriptor(keyPath: \TaskItem.dueDate, ascending: true)
            ],
            animation: .default
        )
        private var tasks: FetchedResults<TaskItem>

        @State private var showingEditor = false
        @State private var selectedTask: TaskItem? = nil

        private var incompleteTasks: [TaskItem] {
            tasks.filter { !$0.isCompleted }
        }
        private var completedTasks: [TaskItem] {
            tasks.filter { $0.isCompleted }
        }
        
        private func tasks(for dateCategory: DateCategory) -> [TaskItem] {
            // ... (This function remains the same)
            let calendar = Calendar.current
            let now = Date()
            let startOfToday = calendar.startOfDay(for: now)
            let tasksToFilter = incompleteTasks
            switch dateCategory {
            case .today:
                return tasksToFilter.filter {
                    guard let dueDate = $0.dueDate else { return false }
                    return calendar.isDateInToday(dueDate)
                }
            case .tomorrow:
                return tasksToFilter.filter {
                    guard let dueDate = $0.dueDate else { return false }
                    return calendar.isDateInTomorrow(dueDate)
                }
            case .nextSevenDays:
                guard let dayAfterTomorrow = calendar.date(byAdding: .day, value: 2, to: startOfToday),
                      let endOfWeek = calendar.date(byAdding: .day, value: 8, to: startOfToday) else { return [] }
                return tasksToFilter.filter {
                    guard let dueDate = $0.dueDate else { return false }
                    return dueDate >= dayAfterTomorrow && dueDate < endOfWeek
                }
            case .upcoming:
                guard let endOfWeek = calendar.date(byAdding: .day, value: 8, to: startOfToday) else { return [] }
                return tasksToFilter.filter {
                    guard let dueDate = $0.dueDate else { return false }
                    return dueDate >= endOfWeek
                }
            case .noDueDate:
                return tasksToFilter.filter { $0.dueDate == nil }
            }
        }

        var body: some View {
            NavigationView {
                List {
                    ForEach(DateCategory.allCases) { category in
                        let categoryTasks = tasks(for: category)
                        if !categoryTasks.isEmpty {
                            Section(header: Text(category.rawValue)) {
                                ForEach(categoryTasks, id: \.id) { task in
                                    TaskRow(task: task, onToggle: { toggleComplete(task) }, onSelect: {
                                        selectedTask = task
                                        showingEditor = true
                                    })
                                }
                                .onDelete { offsets in
                                    deleteTasks(from: categoryTasks, at: offsets)
                                }
                            }
                        }
                    }
                    
                    if !completedTasks.isEmpty {
                        DisclosureGroup("Completed (\(completedTasks.count))") {
                            ForEach(completedTasks, id: \.id) { task in
                                 TaskRow(task: task, onToggle: { toggleComplete(task) }, onSelect: {
                                    selectedTask = task
                                    showingEditor = true
                                })
                            }
                            .onDelete { offsets in
                                deleteTasks(from: completedTasks, at: offsets)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .navigationTitle("Tasks")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            HapticManager.instance.impact(style: .medium)
                            selectedTask = nil
                            showingEditor = true
                        }) {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingEditor) {
                    TaskEditorView(task: $selectedTask)
                        .environment(\.managedObjectContext, viewContext)
                }
            }
        }

        private func deleteTasks(from collection: [TaskItem], at offsets: IndexSet) {
            HapticManager.instance.impact(style: .light)
            withAnimation {
                offsets.map { collection[$0] }.forEach { task in
                    undoManager.itemDeleted(task)
                    NotificationManager.instance.cancelNotification(for: task)
                }
            }
        }

        private func toggleComplete(_ task: TaskItem) {
            HapticManager.instance.impact(style: .light)
            task.isCompleted.toggle()
            if task.isCompleted {
                NotificationManager.instance.cancelNotification(for: task)
            }
            saveContext()
        }

        private func saveContext() {
            do { try viewContext.save() }
            catch {
                viewContext.rollback()
                print("Failed to save tasks:", error)
            }
        }
}

// Enum to define the date categories
enum DateCategory: String, CaseIterable, Identifiable {
    case today = "Today"
    case tomorrow = "Tomorrow"
    case nextSevenDays = "Next 7 Days"
    case upcoming = "Upcoming"
    case noDueDate = "No Due Date"

    var id: String { self.rawValue }
}

// Reusable Task Row View to keep the code clean
struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void
    let onSelect: () -> Void

    var body: some View {
        HStack(spacing: 15) {
            // Checkbox button
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : .gray)
                    .font(.title2)
            }
            .buttonStyle(.plain)

            // Main content button
            Button(action: onSelect) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.title ?? "Untitled Task")
                            .font(.body)
                            .strikethrough(task.isCompleted, color: .primary)
                            .foregroundColor(.primary)
                        
                        if let due = task.dueDate, !task.isCompleted {
                            Text(due, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    if !task.isCompleted {
                        Circle()
                            .fill(TaskPriority(rawValue: task.priority)?.color ?? .clear)
                            .frame(width: 12, height: 12)
                    }
                }
                .contentShape(Rectangle()) // Makes the whole area tappable
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
    }
}
