import Foundation
import CoreData
import SwiftUI
import Combine

// This ObservableObject will manage the state of our undo feature.
class UndoManager: ObservableObject {
    @Published var isShowingToast = false
    
    private var itemToDelete: NSManagedObject?
    private var timer: Timer?

    // Called when a user deletes an item
    func itemDeleted(_ item: NSManagedObject) {
        // Store the item that was "deleted"
        self.itemToDelete = item
        
        // Invalidate any existing timer
        timer?.invalidate()
        
        // Show the toast and start a 5-second countdown
        withAnimation {
            isShowingToast = true
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            // If the timer finishes, permanently delete the item
            self?.confirmDeletion()
        }
    }

    // Called when the user taps the "Undo" button
    func undo() {
        // Cancel the timer and hide the toast
        timer?.invalidate()
        itemToDelete = nil
        withAnimation {
            isShowingToast = false
        }
    }
    
    // Called when the 5-second timer completes
    func confirmDeletion() {
        guard let item = itemToDelete else { return }
        
        // Get the Core Data context from the item
        if let context = item.managedObjectContext {
            context.delete(item)
            do {
                try context.save()
                print("Item permanently deleted.")
            } catch {
                print("Failed to permanently delete item: \(error)")
            }
        }
        
        // Hide the toast
        itemToDelete = nil
        withAnimation(.easeOut(duration: 0.5)) {
            isShowingToast = false
        }
    }
}
