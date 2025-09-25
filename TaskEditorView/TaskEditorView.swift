import SwiftUI
import CoreData

struct TaskEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @Binding var task: TaskItem?

    @State private var title: String = ""
    @State private var hasDueDate: Bool = false
    @State private var dueDate: Date = Date()
    @State private var priority: TaskPriority = .medium
    @State private var hasReminder: Bool = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Title", text: $title)
                    
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases, id: \.self) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                }
                
                Section(header: Text("Date & Time")) {
                    Toggle("Set Due Date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                        Toggle("Remind Me", isOn: $hasReminder.animation())
                    }
                }
            }
            .navigationTitle(task == nil ? "New Task" : "Edit Task")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { saveTask() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let existingTask = task {
                    title = existingTask.title ?? ""
                    // No more Int() casting needed here
                    priority = TaskPriority(rawValue: existingTask.priority) ?? .medium
                    if let existingDate = existingTask.dueDate {
                        dueDate = existingDate
                        hasDueDate = true
                        hasReminder = existingDate > Date() && !existingTask.isCompleted
                    }
                }
            }
        }
    }

    private func saveTask() {
        let isNewTask = task == nil
        let taskToSave = task ?? TaskItem(context: viewContext)
        
        if isNewTask {
            taskToSave.id = UUID()
            taskToSave.isCompleted = false
        }

        taskToSave.title = title.trimmingCharacters(in: .whitespaces)
        // No more Int16() casting needed here, as the types now match
        taskToSave.priority = priority.rawValue
        
        if hasDueDate {
            taskToSave.dueDate = dueDate
            if hasReminder {
                NotificationManager.instance.scheduleNotification(for: taskToSave)
            } else {
                NotificationManager.instance.cancelNotification(for: taskToSave)
            }
        } else {
            taskToSave.dueDate = nil
            NotificationManager.instance.cancelNotification(for: taskToSave)
        }

        do {
            HapticManager.instance.notification(type: .success)
            try viewContext.save()
            dismiss()
        } catch {
            print("Failed to save task: \(error)")
            viewContext.rollback()
        }
    }
}
