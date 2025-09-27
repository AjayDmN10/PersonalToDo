import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [
            // Sort by starred status first, then by date
            NSSortDescriptor(keyPath: \Note.isStarred, ascending: false),
            NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)
        ]
    ) private var allNotes: FetchedResults<Note>

    @State private var showingEditor = false
    
    // Helper function to filter notes for a specific category
    private func notesForCategory(_ category: NoteCategory) -> [Note] {
        return allNotes.filter { $0.category == category.rawValue }
    }
    
    // --- NEW: Helper function to get all starred notes ---
    private var starredNotes: [Note] {
        return allNotes.filter { $0.isStarred }
    }

    var body: some View {
        NavigationView {
            List {
                // --- NEW: A dedicated section for starred notes ---
                Section {
                    NavigationLink(destination: NoteCategoryListView(
                        title: "Starred Notes",
                        notes: starredNotes
                    ).environmentObject(undoManager)) {
                        HStack(spacing: 15) {
                            Text("⭐️")
                                .font(.title)
                            VStack(alignment: .leading) {
                                Text("Starred")
                                    .font(.headline)
                                Text("\(starredNotes.count) notes")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                // Section for all other categories
                Section(header: Text("Categories")) {
                    ForEach(NoteCategory.allCases) { category in
                        NavigationLink(destination: NoteCategoryListView(
                            title: category.rawValue,
                            notes: notesForCategory(category)
                        ).environmentObject(undoManager)) {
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
            }
            .navigationTitle("Notes")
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
