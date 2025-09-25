import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    // Get the UndoManager from the environment
    @EnvironmentObject var undoManager: UndoManager

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    ) private var allNotes: FetchedResults<Note>

    @State private var showingEditor = false
    
    private func notesForCategory(_ category: NoteCategory) -> [Note] {
        return allNotes.filter { $0.category == category.rawValue }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(NoteCategory.allCases) { category in
                    // --- THIS IS THE FIX ---
                    // Pass the undoManager to the destination view
                    NavigationLink(destination: NoteCategoryListView(
                        category: category,
                        notes: notesForCategory(category)
                    ).environmentObject(undoManager)) { // <-- Add this line
                        HStack(spacing: 15) {
                            Text(category.emoji)
                                .font(.title)
                            
                            VStack(alignment: .leading) {
                                Text(category.rawValue)
                                    .font(.headline)
                                Text("\(notesForCategory(category).count) notes")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Note Categories")
            .toolbar {
                Button(action: {
                    HapticManager.instance.impact(style: .medium)
                    showingEditor = true
                }) {
                    Label("Add", systemImage: "plus")
                }
            }
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: .constant(nil))
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
}
