//
//  DataExporter.swift
//  PersonalToDo
//
//  Created by Ajay  Subash on 23/09/25.
//


import Foundation
import CoreData

struct DataExporter {

    // Main function to generate and save the CSV file
    func exportData(context: NSManagedObjectContext) -> URL? {
        let csvString = generateCSV(context: context)
        return saveCSV(csvString: csvString)
    }

    // Generates a single CSV string from all data types
    private func generateCSV(context: NSManagedObjectContext) -> String {
        var csv = "Type,Title,Content/Details,Date,Amount,Is Completed\n"

        // Export Notes
        let notesRequest: NSFetchRequest<Note> = Note.fetchRequest()
        do {
            let notes = try context.fetch(notesRequest)
            for note in notes {
                let title = escapeCSV(note.title ?? "No Title")
                let content = escapeCSV(note.content ?? "")
                let date = formatDate(note.timestamp)
                csv += "Note,\(title),\(content),\(date),,\n"
            }
        } catch {
            print("Failed to fetch notes: \(error)")
        }

        csv += "\n" // Add a blank line between sections

        // Export Tasks
        let tasksRequest: NSFetchRequest<TaskItem> = TaskItem.fetchRequest()
        do {
            let tasks = try context.fetch(tasksRequest)
            for task in tasks {
                let title = escapeCSV(task.title ?? "No Title")
                let dueDate = formatDate(task.dueDate)
                let completed = task.isCompleted ? "Yes" : "No"
                csv += "Task,\(title),,\(dueDate),,\(completed)\n"
            }
        } catch {
            print("Failed to fetch tasks: \(error)")
        }

        csv += "\n" // Add a blank line between sections

        // Export Transactions
        let transactionsRequest: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        do {
            let transactions = try context.fetch(transactionsRequest)
            for transaction in transactions {
                let title = escapeCSV(transaction.title ?? "No Title")
                let type = escapeCSV(transaction.type ?? "")
                let date = formatDate(transaction.date)
                let amount = String(transaction.amount)
                csv += "Transaction,\(title),\(type),\(date),\(amount),\n"
            }
        } catch {
            print("Failed to fetch transactions: \(error)")
        }

        return csv
    }

    // Saves the CSV string to a temporary file and returns the URL
    private func saveCSV(csvString: String) -> URL? {
        let fileManager = FileManager.default
        let tempDirectory = fileManager.temporaryDirectory
        let fileName = "PersonalToDo_Backup.csv"
        let fileURL = tempDirectory.appendingPathComponent(fileName)

        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Failed to save CSV file: \(error)")
            return nil
        }
    }

    // Helper to format dates consistently
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: date)
    }

    // Helper to escape characters that could break the CSV format
    private func escapeCSV(_ field: String) -> String {
        let needsQuotes = field.contains(",") || field.contains("\"") || field.contains("\n")
        if needsQuotes {
            let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\n\(escaped)\"\n"
        }
        return field
    }
}