import Foundation
import CoreData

struct DataImporter {

    // Main function to read a CSV file and import the data
    func importData(from url: URL, context: NSManagedObjectContext) {
        do {
            let csvString = try String(contentsOf: url)
            parseAndSave(csvString: csvString, context: context)
        } catch {
            print("Failed to read CSV file: \(error)")
        }
    }

    // Parses the CSV string and saves the data to Core Data
    private func parseAndSave(csvString: String, context: NSManagedObjectContext) {
        let rows = csvString.components(separatedBy: "\n")
        let dateFormatter = ISO8601DateFormatter()

        // Skip the header row
        for row in rows.dropFirst() {
            let columns = row.components(separatedBy: ",")
            guard columns.count >= 6 else { continue }

            let type = columns[0]
            let title = columns[1]
            let contentDetails = columns[2]
            let dateString = columns[3]
            let amountString = columns[4]
            let isCompletedString = columns[5]

            switch type {
            case "Note":
                let newNote = Note(context: context)
                newNote.title = title
                newNote.content = contentDetails
                newNote.timestamp = dateFormatter.date(from: dateString) ?? Date()

            case "Task":
                let newTask = TaskItem(context: context)
                newTask.title = title
                newTask.dueDate = dateFormatter.date(from: dateString)
                newTask.isCompleted = (isCompletedString == "Yes")
                // You can set a default priority or parse it from the CSV if you add it to the export
                newTask.priority = 1 // Medium priority

            case "Transaction":
                let newTransaction = Transaction(context: context)
                newTransaction.title = title
                newTransaction.type = contentDetails // In the export, "type" is in the "Content/Details" column
                newTransaction.date = dateFormatter.date(from: dateString)
                newTransaction.amount = Double(amountString) ?? 0.0

            default:
                break
            }
        }

        do {
            try context.save()
            print("Data imported successfully!")
        } catch {
            print("Failed to save imported data: \(error)")
            context.rollback()
        }
    }
}
