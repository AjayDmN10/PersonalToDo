import SwiftUI
import CoreData

struct FinanceView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(key: "date", ascending: false)],
        animation: .default
    )
    private var transactions: FetchedResults<Transaction>

    @State private var showingAddTransaction = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""

    // MARK: - Summary
    private var totalIncome: Double {
        transactions.filter { ($0.type ?? "") == "Income" }.map { $0.amount }.reduce(0, +)
    }

    private var totalExpense: Double {
        transactions.filter { ($0.type ?? "") == "Expense" }.map { $0.amount }.reduce(0, +)
    }

    private var balance: Double {
        totalIncome - totalExpense
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {

                // Summary Card
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "arrow.up.right.circle.fill")
                            .foregroundColor(.green)
                        Text("Income")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.2f", totalIncome))
                            .font(.headline.bold())
                    }
                    HStack {
                        Image(systemName: "arrow.down.left.circle.fill")
                            .foregroundColor(.red)
                        Text("Expense")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.2f", totalExpense))
                            .font(.headline.bold())
                    }
                    Divider()
                    HStack {
                        Image(systemName: "equal.circle.fill")
                            .foregroundColor(.blue)
                        Text("Balance")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.2f", balance))
                            .font(.headline.bold())
                    }
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                .padding(.horizontal)


                // Transactions list
                if transactions.isEmpty {
                    Spacer()
                    Text("No Transactions Yet")
                        .foregroundColor(.secondary)
                    Spacer()
                } else {
                    List {
                        ForEach(transactions) { txn in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(txn.title ?? "Untitled")
                                        .font(.headline)
                                    // --- THIS IS THE UPDATED LINE ---
                                    if let date = txn.date {
                                        Text(date, format: .dateTime.day().month().hour().minute())
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Text(formattedAmount(for: txn))
                                    .font(.headline.bold())
                                    .foregroundColor((txn.type ?? "") == "Income" ? .green : .red)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        }
                        .onDelete(perform: deleteTransactions)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                }

                Spacer()
            }
            .background(Color(.systemBackground).ignoresSafeArea()) // Set a consistent background color
            .navigationTitle("Finance")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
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

    // MARK: - Helpers (code remains the same)
    private func formattedAmount(for txn: Transaction) -> String {
        let sign = (txn.type ?? "") == "Income" ? "+" : "-"
        return "\(sign)\(String(format: "%.2f", txn.amount))"
    }

    private func deleteTransactions(offsets: IndexSet) {
        withAnimation {
            offsets.map { transactions[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    private func saveContext() {
        do { try viewContext.save() }
        catch {
            print("FinanceView save error: \(error)")
        }
    }
}


// MARK: - AddTransactionView (in same file so compiler finds it)
struct AddTransactionView: View {
    enum AddResult {
        case success
        case failure(Error)
    }

    // Completion handler to notify parent when done (or error)
    var completion: (AddResult) -> Void

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var type: String = "Expense"
    @State private var date: Date = Date()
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
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("Add Transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTransaction()
                    }
                }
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

        // Accept both "12.34" and "12,34" by normalizing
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


// MARK: - Preview
#if DEBUG
struct FinanceView_Previews: PreviewProvider {
    static var previews: some View {
        FinanceView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
#endif
