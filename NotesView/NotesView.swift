import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext

    // Fetch all notes, sorted by timestamp
    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    ) private var allNotes: FetchedResults<Note>

    @State private var showingEditor = false
    
    // Helper function to filter notes for a specific category
    private func notesForCategory(_ category: NoteCategory) -> [Note] {
        return allNotes.filter { $0.category == category.rawValue }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(NoteCategory.allCases) { category in
                    NavigationLink(destination: NoteCategoryListView(
                        category: category,
                        notes: notesForCategory(category)
                    )) {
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
                // When creating a new note, selectedNote is nil
                NoteEditorView(note: .constant(nil))
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
}
