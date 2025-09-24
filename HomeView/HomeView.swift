import SwiftUI
import CoreData

struct HomeView: View {
    @AppStorage("username") private var storedUsername = ""
    @Binding var selectedTab: ContentView.Tab

    // Fetch requests for dashboard data
    @FetchRequest(
        entity: TaskItem.entity(),
        // Only tasks that are NOT completed AND are due today or in the past
        sortDescriptors: [NSSortDescriptor(keyPath: \TaskItem.priority, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == NO AND (dueDate <= %@ OR dueDate == NIL)", Date() as NSDate),
        animation: .default
    )
    private var tasks: FetchedResults<TaskItem>

    @FetchRequest(
        entity: Transaction.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Transaction.date, ascending: false)]
    )
    private var transactions: FetchedResults<Transaction>

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    )
    private var notes: FetchedResults<Note>
    
    // --- Computed Properties for the dashboard ---
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "Good Morning"
        case 12..<18: return "Good Afternoon"
        default: return "Good Evening"
        }
    }
    
    private var greetingEmoji: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "☀️"
        case 12..<18: return "🌤️"
        default: return "🌙"
        }
    }
    
    private var balance: Double {
        let income = transactions.filter { $0.type == "Income" }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.type == "Expense" }.reduce(0) { $0 + $1.amount }
        return income - expense
    }
    
    private var recentNote: Note? {
        notes.first
    }

    // --- VIEW BODY ---
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                
                // --- Greeting Header ---
                HStack {
                    Text("\(greetingEmoji) \(greeting),")
                    Text(storedUsername.isEmpty ? "User" : storedUsername)
                        .bold()
                }
                .font(.system(.largeTitle, design: .rounded))
                .padding(.horizontal)

                // --- Dashboard Grid ---
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    
                    // Financial Summary Card
                    DashboardCard(
                        title: "Balance",
                        iconName: "dollarsign.circle.fill",
                        iconColor: .green,
                        onTap: { selectedTab = .finance }
                    ) {
                        Text(String(format: "$%.2f", balance))
                            .font(.system(.title, design: .rounded).bold())
                            .foregroundColor(.primary)
                    }

                    // Tasks Card
                    DashboardCard(
                        title: "Priorities",
                        iconName: "checkmark.circle.fill",
                        iconColor: .blue,
                        onTap: { selectedTab = .tasks }
                    ) {
                        if tasks.isEmpty {
                            Text("All caught up!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            Text("\(tasks.count) pending")
                                .font(.system(.title, design: .rounded).bold())
                                .foregroundColor(.primary)
                        }
                    }
                }
                .padding(.horizontal)

                // Recent Note Card (Full Width)
                DashboardCard(
                    title: "Recent Note",
                    iconName: "note.text",
                    iconColor: .orange,
                    onTap: { selectedTab = .notes }
                ) {
                    if let note = recentNote {
                        Text(note.title ?? "Untitled Note")
                            .font(.headline)
                            .lineLimit(1)
                        Text(note.content ?? "")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    } else {
                        Text("No recent notes.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)

            }
            .padding(.top, 20)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
}


// --- Reusable Dashboard Card View ---
struct DashboardCard<Content: View>: View {
    let title: String
    let iconName: String
    let iconColor: Color
    let onTap: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        Button(action: {
            HapticManager.instance.impact(style: .light)
            onTap()
        }) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: iconName)
                        .foregroundColor(iconColor)
                    Text(title)
                        .font(.headline)
                    Spacer()
                }
                
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
}
