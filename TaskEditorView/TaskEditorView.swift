import SwiftUI
import CoreData

struct TaskEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @Binding var task: TaskItem?

    @State private var title: String = ""
    @State private var dueDate: Date = Date()
    @State private var hasDueDate: Bool = false
    @State private var priority: TaskPriority = .medium // New state for priority

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Title", text: $title)
                    
                    // New Priority Picker
                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { priority in
                            Text(priority.title).tag(priority)
                        }
                    }

                    Toggle("Set Due Date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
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
                    // Load existing priority, defaulting to medium if not set
                    priority = TaskPriority(rawValue: existingTask.priority) ?? .medium
                    if let existingDate = existingTask.dueDate {
                        dueDate = existingDate
                        hasDueDate = true
                    }
                }
            }
        }
    }

    private func saveTask() {
        if task == nil {
            task = TaskItem(context: viewContext)
            task?.isCompleted = false
        }
        task?.title = title.trimmingCharacters(in: .whitespaces)
        task?.dueDate = hasDueDate ? dueDate : nil
        task?.priority = priority.rawValue // Save the selected priority

        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Failed to save task:", error)
            viewContext.rollback()
        }
    }
}
