import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("username") private var username: String = "User"
    
    // Binding to allow this view to change the selected tab in ContentView
    @Binding var selectedTab: ContentView.Tab

    // --- UPDATED FETCH REQUEST FOR TASKS ---
    // Fetches incomplete tasks that are due today or in the past
    @FetchRequest(
        entity: TaskItem.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \TaskItem.priority, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == NO AND (dueDate <= %@ OR dueDate == NIL)", Date() as NSDate),
        animation: .default)
    private var tasks: FetchedResults<TaskItem>

    @FetchRequest(
        entity: Transaction.entity(),
        sortDescriptors: []
    ) private var transactions: FetchedResults<Transaction>
    
    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    ) private var notes: FetchedResults<Note>

    private var balance: Double {
        let income = transactions.filter { $0.type == "Income" }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.type == "Expense" }.reduce(0) { $0 + $1.amount }
        return income - expense
    }

    // --- UPDATED GREETING LOGIC ---
    private var greeting: (text: String, icon: String) {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return ("Good Morning", "sun.max.fill")
        case 12..<18: return ("Good Afternoon", "cloud.sun.fill")
        default: return ("Good Evening", "moon.stars.fill")
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // --- AESTHETIC GREETING HEADER ---
                    HStack {
                        VStack(alignment: .leading) {
                            Text(greeting.text)
                                .font(.title2)
                                .foregroundColor(.secondary)
                            Text(username + "!")
                                .font(.title.bold())
                        }
                        Spacer()
                        Image(systemName: greeting.icon)
                            .font(.largeTitle)
                            .foregroundColor(.accentColor)
                    }
                    .padding(.horizontal)

                    // --- FINANCE SUMMARY CARD (Button) ---
                    Button(action: { selectedTab = .finance }) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "chart.pie.fill")
                                Text("Financial Summary")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            Text(String(format: "$%.2f", balance))
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(balance >= 0 ? .green : .red)
                            Text("Current Balance")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary) // Ensure text color is correct
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 10)
                        .padding(.horizontal)
                    }

                    // --- TASKS SUMMARY CARD (Button) ---
                    Button(action: { selectedTab = .tasks }) {
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "list.bullet.clipboard.fill")
                                Text("Today's Priorities")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .padding([.top, .horizontal])

                            if tasks.isEmpty {
                                Text("You're all caught up!")
                                    .foregroundColor(.secondary)
                                    .padding()
                            } else {
                                ForEach(tasks.prefix(3)) { task in
                                    HStack {
                                        TaskPriority(rawValue: task.priority)?.indicator
                                        Text(task.title ?? "Untitled")
                                        Spacer()
                                    }
                                    .padding(.vertical, 8)
                                }
                                .padding(.horizontal)
                            }
                        }
                        .foregroundColor(.primary)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 10)
                        .padding(.horizontal)
                    }
                    
                    // --- RECENT NOTE CARD (Button) ---
                    Button(action: { selectedTab = .notes }) {
                         VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "note.text")
                                Text("Recent Note")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .padding([.top, .horizontal])
                            
                            if let recentNote = notes.first {
                                Text(recentNote.title ?? "Untitled Note")
                                    .font(.body.weight(.semibold))
                                    .padding(.horizontal)
                                Text(recentNote.content ?? "")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                    .padding([.horizontal, .bottom])
                            } else {
                                 Text("No recent notes.")
                                    .foregroundColor(.secondary)
                                    .padding()
                            }
                        }
                        .foregroundColor(.primary)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 10)
                        .padding(.horizontal)
                    }

                    Spacer()
                }
                .padding(.top)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarHidden(true)
        }
    }
}
