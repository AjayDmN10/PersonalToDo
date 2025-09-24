import SwiftUI
import CoreData

struct TasksView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        entity: TaskItem.entity(),
        sortDescriptors: [
            NSSortDescriptor(key: "isCompleted", ascending: true),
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
            VStack {
                if tasks.isEmpty {
                    EmptyStateView(
                        systemImageName: "checkmark.circle.badge.plus",
                        title: "No Tasks Yet",
                        message: "All clear! Tap the + button to add a new task and get organized."
                    )
                } else {
                    List {
                        ForEach(tasks) { task in
                            HStack(spacing: 15) {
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
                                    HStack {
                                        // This is the line that was causing the error
                                        TaskPriority(rawValue: task.priority)?.indicator
                                        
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
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        .onDelete(perform: deleteTasks)
                    }
                    .listStyle(.plain)
                }
            }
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

    private func deleteTasks(offsets: IndexSet) {
        withAnimation {
            HapticManager.instance.impact(style: .light)
            offsets.map { tasks[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    private func toggleComplete(_ task: TaskItem) {
        HapticManager.instance.impact(style: .light)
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
