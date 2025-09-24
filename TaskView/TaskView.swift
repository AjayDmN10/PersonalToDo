import SwiftUI
import CoreData

struct TasksView: View {
    @Environment(\.managedObjectContext) private var viewContext

    // Updated fetch request to sort by priority first, then due date
    @FetchRequest(
        entity: TaskItem.entity(),
        sortDescriptors: [
            NSSortDescriptor(key: "priority", ascending: false),
            NSSortDescriptor(key: "dueDate", ascending: true)
        ],
        animation: .default
    )
    private var tasks: FetchedResults<TaskItem>

    @State private var showingEditor = false
    @State private var selectedTask: TaskItem? = nil

    var body: some View {
        NavigationView {
            List {
                ForEach(tasks) { task in
                    HStack(spacing: 0) {
                        // New Priority Indicator
                        Rectangle()
                            .fill(TaskPriority(rawValue: task.priority)?.color ?? .gray)
                            .frame(width: 6)
                            .padding(.trailing, 12)

                        // Main Task Content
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
                                        .foregroundColor(.primary)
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
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 4)
                }
                .onDelete(perform: deleteTasks)
            }
            .listStyle(.plain)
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
