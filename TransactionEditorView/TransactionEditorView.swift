import SwiftUI
import CoreData

struct TransactionEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var amount: String = ""
    @State private var category: String = ""
    @State private var date = Date()
    @State private var type = "Expense"

    let types = ["Income", "Expense"]

    var body: some View {
        NavigationView {
            Form {
                TextField("Amount", text: $amount)
                    .keyboardType(.decimalPad)
                TextField("Category", text: $category)
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Picker("Type", selection: $type) {
                    ForEach(types, id: \.self) { t in
                        Text(t)
                    }
                }
            }
            .navigationTitle("New Transaction")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveTransaction() }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func saveTransaction() {
        guard let amt = Double(amount) else { return }

        let txn = Transaction(context: viewContext)
        txn.amount = amt
        txn.title = type
        txn.date = date
        txn.type = type

        try? viewContext.save()
        dismiss()
    }
}
