import SwiftUI
import CoreData
import Charts // Import the native Charts framework

struct HomeView: View {
    @AppStorage("username") private var storedUsername = ""
    @Binding var selectedTab: ContentView.Tab

    // --- DATA FETCH REQUESTS ---
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \TaskItem.priority, ascending: false), NSSortDescriptor(keyPath: \TaskItem.dueDate, ascending: true)])
    private var allTasks: FetchedResults<TaskItem>

    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \Transaction.date, ascending: false)])
    private var transactions: FetchedResults<Transaction>

    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)])
    private var notes: FetchedResults<Note>
    
    // --- COMPUTED PROPERTIES FOR THE DASHBOARD ---
    
    // Greeting Logic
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
    
    // Financial Data Logic
    private var balance: Double {
        let income = transactions.filter { $0.type == "Income" }.reduce(0) { $0 + $1.amount }
        let expense = transactions.filter { $0.type == "Expense" }.reduce(0) { $0 + $1.amount }
        return income - expense
    }

    var monthlyChartData: [DailyExpense] {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())

        let monthlyExpenses = transactions.filter {
            guard let date = $0.date, $0.type == "Expense" else { return false }
            let month = calendar.component(.month, from: date)
            let year = calendar.component(.year, from: date)
            return month == currentMonth && year == currentYear
        }
        
        let groupedByDay = Dictionary(grouping: monthlyExpenses) { expense -> Date in
            return calendar.startOfDay(for: expense.date!)
        }
        
        return groupedByDay.map { (day, transactions) in
            let total = transactions.reduce(0) { $0 + $1.amount }
            return DailyExpense(day: day, amount: total)
        }.sorted(by: { $0.day < $1.day })
    }

    // Task Progress Logic
    private var todaysTasks: [TaskItem] {
        allTasks.filter { Calendar.current.isDateInToday($0.dueDate ?? Date.distantPast) }
    }
    
    private var taskCompletionProgress: Double {
        guard !todaysTasks.isEmpty else { return 1.0 } // Show 100% if no tasks
        let completedTasks = todaysTasks.filter { $0.isCompleted }.count
        return Double(completedTasks) / Double(todaysTasks.count)
    }
    
    // Recent Note Logic
    private var recentNote: Note? {
        notes.first
    }
    
    // --- VIEW BODY ---
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                
                // --- REFINED GREETING HEADER ---
                HStack(spacing: 5) {
                    Text("\(greeting),")
                    Text(storedUsername.isEmpty ? "User" : storedUsername)
                        .fontWeight(.bold)
                    Text(greetingEmoji)
                    Spacer() // Pushes the greeting to the left
                }
                .font(.title2) // Use the default, smaller font
                .lineLimit(1) // Ensure it stays on a single line
                .minimumScaleFactor(0.8) // Allow it to shrink if the name is too long
                .padding(.horizontal)

                // --- FINANCIAL SUMMARY CARD ---
                DashboardCard(
                    title: "Financial Summary",
                    iconName: "dollarsign.circle.fill",
                    iconColor: .green,
                    onTap: { selectedTab = .finance }
                ) {
                    VStack(alignment: .leading) {
                        Text(String(format: "$%.2f", balance))
                            .font(.system(.title, design: .rounded).bold())
                            .foregroundColor(.primary)
                        Text("Current Balance")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if monthlyChartData.isEmpty {
                            Text("No expenses this month to display.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding(.top)
                        } else {
                            Chart(monthlyChartData) { dataPoint in
                                BarMark(
                                    x: .value("Day", dataPoint.day, unit: .day),
                                    y: .value("Amount", dataPoint.amount)
                                )
                                .foregroundStyle(Color.green.gradient)
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day)) { value in
                                    AxisGridLine()
                                    AxisTick()
                                    AxisValueLabel(format: .dateTime.day())
                                }
                            }
                            .frame(height: 150)
                            .padding(.top)
                        }
                    }
                }
                .padding(.horizontal)

                // --- TODAY'S PROGRESS CARD ---
                DashboardCard(
                    title: "Today's Progress",
                    iconName: "checkmark.circle.fill",
                    iconColor: .blue,
                    onTap: { selectedTab = .tasks }
                ) {
                    VStack(spacing: 10) {
                        HStack {
                            Text("\(Int(taskCompletionProgress * 100))%")
                                .font(.system(.subheadline, design: .rounded).bold())
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.blue.opacity(0.2))
                                    Capsule()
                                        .fill(Color.blue.gradient)
                                        .frame(width: geo.size.width * taskCompletionProgress)
                                        .animation(.easeOut, value: taskCompletionProgress)
                                }
                            }
                            .frame(height: 12)
                        }
                        Divider().padding(.vertical, 5)
                        if todaysTasks.isEmpty {
                            Text("You're all caught up for today!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                        } else {
                            VStack(alignment: .leading) {
                                ForEach(todaysTasks.prefix(3)) { task in
                                    HStack {
                                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(task.isCompleted ? .green : .blue)
                                        Text(task.title ?? "Untitled")
                                            .strikethrough(task.isCompleted, color: .secondary)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Circle()
                                            .fill(TaskPriority(rawValue: Int16(task.priority))?.color ?? .gray)
                                            .frame(width: 8, height: 8)
                                    }
                                    .padding(.bottom, 5)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                // --- RECENT NOTE CARD ---
                DashboardCard(
                    title: "Recent Note",
                    iconName: "note.text",
                    iconColor: .orange,
                    onTap: { selectedTab = .notes }
                ) {
                    if let note = recentNote {
                        VStack(alignment: .leading) {
                            Text(note.title ?? "Untitled Note")
                                .font(.headline)
                                .lineLimit(1)
                            Text(note.content ?? "No additional content.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                                .padding(.top, 1)
                        }
                    } else {
                        Text("You haven't written any notes yet.")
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

// Struct to hold data for the chart
struct DailyExpense: Identifiable {
    let id = UUID()
    let day: Date
    let amount: Double
}

// Reusable Dashboard Card View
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
