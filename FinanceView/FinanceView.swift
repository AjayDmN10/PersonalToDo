import SwiftUI
import CoreData

struct FinanceView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Transaction.date, ascending: false)],
        animation: .default
    )
    private var transactions: FetchedResults<Transaction>

    @State private var searchText = ""
    @State private var showingAddTransaction = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // --- COMPUTED PROPERTIES ---
    var filteredTransactions: [Transaction] {
        if searchText.isEmpty {
            return Array(transactions)
        } else {
            return transactions.filter {
                $0.title?.localizedCaseInsensitiveContains(searchText) ?? false ||
                $0.category?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }

    var monthlyTransactions: [Transaction] {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: Date())
        let currentYear = calendar.component(.year, from: Date())
        return transactions.filter {
            guard let date = $0.date else { return false }
            let month = calendar.component(.month, from: date)
            let year = calendar.component(.year, from: date)
            return month == currentMonth && year == currentYear
        }
    }
    
    private var monthlyIncome: Double {
        monthlyTransactions.filter { $0.type == "Income" }.reduce(0, { $0 + $1.amount })
    }
    private var monthlyExpense: Double {
        monthlyTransactions.filter { $0.type == "Expense" }.reduce(0, { $0 + $1.amount })
    }
    
    // --- VIEW BODY ---
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // --- INTERACTIVE MONTHLY SUMMARY CARD ---
                VStack(spacing: 12) {
                    HStack {
                        Text("This Month's Summary")
                            .font(.headline)
                        Spacer()
                        // --- NEW DETAILS BUTTON ---
                        NavigationLink(destination: MonthlyDetailView(monthlyTransactions: monthlyTransactions)) {
                            HStack(spacing: 4) {
                                Text("Details")
                                Image(systemName: "chevron.right.circle.fill")
                            }
                            .font(.subheadline)
                        }
                    }
                    
                    HStack {
                        StatView(title: "Income", amount: monthlyIncome, color: .green)
                        StatView(title: "Expense", amount: monthlyExpense, color: .red)
                        StatView(title: "Balance", amount: monthlyIncome - monthlyExpense, color: .blue)
                    }
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 10)
                .padding()

                // --- TRANSACTION LIST ---
                if transactions.isEmpty {
                    EmptyStateView(
                        systemImageName: "dollarsign.arrow.circlepath",
                        title: "No Transactions Yet",
                        message: "Tap the + button to add your first income or expense."
                    )
                } else {
                    List {
                        Section(header: Text(searchText.isEmpty ? "All Transactions" : "Search Results")) {
                            ForEach(filteredTransactions) { txn in
                                TransactionRowView(transaction: txn)
                            }
                            .onDelete(perform: deleteTransactions)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .searchable(text: $searchText, prompt: "Search by Title or Category")
                }
            }
            .navigationTitle("Finance")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        HapticManager.instance.impact(style: .medium)
                        showingAddTransaction = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTransaction) {
                AddTransactionView { result in
                    switch result {
                    case .success:
                        showingAddTransaction = false
                    case .failure(let err):
                        errorMessage = err.localizedDescription
                        showErrorAlert = true
                    }
                }
                .environment(\.managedObjectContext, viewContext)
            }
            .alert(isPresented: $showErrorAlert) {
                Alert(title: Text("Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
            }
        }
    }
    
    private func deleteTransactions(offsets: IndexSet) {
            let transactionsToDelete = offsets.map { filteredTransactions[$0] }
            withAnimation {
                transactionsToDelete.forEach { transaction in
                    // Instead of deleting, pass the transaction to the undo manager
                    undoManager.itemDeleted(transaction)
                }
            }
        }
}

// --- HELPER VIEWS ---

struct StatView: View {
    let title: String
    let amount: Double
    let color: Color

    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(String(format: "$%.2f", amount))
                .font(.title3.bold())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TransactionRowView: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 15) {
            if transaction.type == "Expense", let category = TransactionCategory(rawValue: transaction.category ?? "") {
                Image(systemName: category.systemImageName)
                    .font(.title2)
                    .foregroundColor(.accentColor)
                    .frame(width: 30)
            } else {
                Image(systemName: "arrow.up.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                    .frame(width: 30)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title ?? "Untitled")
                    .font(.headline)
                if let date = transaction.date {
                    Text(date, format: .dateTime.day().month().hour().minute())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            Text(formattedAmount(for: transaction))
                .font(.headline.bold())
                .foregroundColor(transaction.type == "Income" ? .green : .red)
        }
        .padding(.vertical, 8)
    }

    private func formattedAmount(for txn: Transaction) -> String {
        let sign = txn.type == "Income" ? "+" : "-"
        return "\(sign)$\(String(format: "%.2f", txn.amount))"
    }
}

// --- ADD TRANSACTION VIEW ---
struct AddTransactionView: View {
    enum AddResult {
        case success
        case failure(Error)
    }

    var completion: (AddResult) -> Void

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var type: String = "Expense"
    @State private var date: Date = Date()
    @State private var category: TransactionCategory = .other
    @State private var showValidationAlert = false
    @State private var validationMessage = ""

    let types = ["Expense", "Income"]

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                    Picker("Type", selection: $type) {
                        ForEach(types, id: \.self) { t in Text(t) }
                    }
                    .pickerStyle(.segmented)

                    if type == "Expense" {
                        Picker("Category", selection: $category) {
                            ForEach(TransactionCategory.allCases) { cat in
                                Text(cat.rawValue).tag(cat)
                            }
                        }
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("Add Transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { saveTransaction() } }
            }
            .alert(isPresented: $showValidationAlert) {
                Alert(title: Text("Validation"), message: Text(validationMessage), dismissButton: .default(Text("OK")))
            }
        }
    }

    private func saveTransaction() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            validationMessage = "Please enter a title."
            showValidationAlert = true
            return
        }

        let normalized = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amt = Double(normalized) else {
            validationMessage = "Please enter a valid number for amount."
            showValidationAlert = true
            return
        }

        let txn = Transaction(context: viewContext)
        txn.title = trimmed
        txn.amount = amt
        txn.type = type
        txn.date = date
        if type == "Expense" {
            txn.category = category.rawValue
        }

        do {
            try viewContext.save()
            completion(.success)
            dismiss()
        } catch {
            viewContext.rollback()
            completion(.failure(error))
        }
    }
}

// --- PREVIEW PROVIDER ---
#if DEBUG
struct FinanceView_Previews: PreviewProvider {
    static var previews: some View {
        FinanceView()
            .environmentObject(UndoManager())
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
#endif
