import SwiftUI
import CoreData

struct TasksView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        entity: TaskItem.entity(),
        sortDescriptors: [NSSortDescriptor(key: "dueDate", ascending: true)],
        animation: .default
    )
    private var tasks: FetchedResults<TaskItem>

    @State private var showingEditor = false
    @State private var selectedTask: TaskItem? = nil

    var body: some View {
        NavigationView {
            List {
                ForEach(tasks) { task in
                    HStack {
                        Button(action: { toggleComplete(task) }) {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(task.isCompleted ? .green : .gray)
                                .imageScale(.large)
                        }
                        .buttonStyle(BorderlessButtonStyle())

                        Button(action: {
                            selectedTask = task
                            showingEditor = true
                        }) {
                            VStack(alignment: .leading) {
                                Text(task.title ?? "Untitled Task")
                                    .font(.body)
                                    .strikethrough(task.isCompleted, color: .black)
                                if let due = task.dueDate {
                                    Text(due, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .onDelete(perform: deleteTasks)
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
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

    private func deleteTasks(offsets: IndexSet) {
        withAnimation {
            offsets.map { tasks[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    private func toggleComplete(_ task: TaskItem) {
        task.isCompleted.toggle()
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
