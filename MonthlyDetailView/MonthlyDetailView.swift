import SwiftUI
import CoreData

// This is a new, detailed view for the monthly summary.
struct MonthlyDetailView: View {
    let monthDate: Date // Added to allow for a dynamic title
    let monthlyTransactions: [Transaction]
    
    // Formatter for the navigation title
    private var monthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    // Calculate the total expense for a given category
    private func totalForCategory(_ category: TransactionCategory) -> Double {
        return monthlyTransactions
            .filter { $0.category == category.rawValue }
            .reduce(0) { $0 + $1.amount }
    }
    
    // Filter transactions for a specific category
    private func transactionsForCategory(_ category: TransactionCategory) -> [Transaction] {
        return monthlyTransactions
            .filter { $0.category == category.rawValue }
            .sorted { $0.date ?? Date() > $1.date ?? Date() }
    }

    var body: some View {
        List {
            Section(header: Text("Expenses by Category")) {
                ForEach(TransactionCategory.allCases) { category in
                    // Only show categories that have expenses
                    if totalForCategory(category) > 0 {
                        NavigationLink(destination: CategoryTransactionListView(
                            category: category,
                            transactions: transactionsForCategory(category)
                        )) {
                            HStack {
                                Image(systemName: category.systemImageName)
                                    .foregroundColor(.accentColor)
                                Text(category.rawValue)
                                Spacer()
                                Text(String(format: "-$%.2f", totalForCategory(category)))
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("\(monthFormatter.string(from: monthDate)) Breakdown")
    }
}

// This is a new view to show the list of transactions for a single category.
struct CategoryTransactionListView: View {
    let category: TransactionCategory
    let transactions: [Transaction]
    
    var body: some View {
        List {
            ForEach(transactions) { txn in
                TransactionRowView(transaction: txn)
            }
        }
        .navigationTitle(category.rawValue)
    }
}
