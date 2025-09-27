import Foundation
import CoreData

struct DataImporter {

    // Main function to read a CSV file and import the data
    // It now returns a Bool to indicate success or failure.
    func importData(from url: URL, context: NSManagedObjectContext) -> Bool {
        do {
            let csvString = try String(contentsOf: url, encoding: .utf8)
            return parseAndSave(csvString: csvString, context: context)
        } catch {
            print("Failed to read CSV file: \(error)")
            return false
        }
    }

    // Parses the CSV string and saves the data to Core Data
    private func parseAndSave(csvString: String, context: NSManagedObjectContext) -> Bool {
        let rows = csvString.components(separatedBy: .newlines)
        let dateFormatter = ISO8601DateFormatter()

        // Skip the header row and any empty lines
        for row in rows.dropFirst().filter({ !$0.isEmpty }) {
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
                // Set default values for other attributes if needed
                newNote.category = "Other"
                newNote.isStarred = false


            case "Task":
                let newTask = TaskItem(context: context)
                newTask.id = UUID()
                newTask.title = title
                newTask.dueDate = dateFormatter.date(from: dateString)
                newTask.isCompleted = (isCompletedString == "Yes")
                newTask.priority = 1 // Default to Medium priority

            case "Transaction":
                let newTransaction = Transaction(context: context)
                newTransaction.title = title
                newTransaction.type = contentDetails
                newTransaction.date = dateFormatter.date(from: dateString)
                newTransaction.amount = Double(amountString) ?? 0.0
                newTransaction.category = "Other"


            default:
                // Skips any row that doesn't match the expected types
                print("Skipping unknown type: \(type)")
            }
        }

        do {
            try context.save()
            print("Data imported successfully!")
            return true // Return true on success
        } catch {
            print("Failed to save imported data: \(error)")
            context.rollback()
            return false // Return false on failure
        }
    }
}
