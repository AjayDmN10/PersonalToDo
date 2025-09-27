import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager

    // This fetch request remains to get the counts for the category list
    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: []
    ) private var allNotes: FetchedResults<Note>

    @State private var showingEditor = false
    
    // Helper function to get the count of notes for a specific category
    private func noteCount(for category: NoteCategory) -> Int {
        return allNotes.filter { $0.category == category.rawValue }.count
    }
    
    // Helper function to get the count of all starred notes
    private var starredNoteCount: Int {
        return allNotes.filter { $0.isStarred }.count
    }

    var body: some View {
        NavigationView {
            List {
                // --- STARRED SECTION (NOW PASSES A PREDICATE) ---
                Section {
                    NavigationLink(destination: NoteCategoryListView(
                        title: "Starred Notes",
                        predicate: NSPredicate(format: "isStarred == YES")
                    ).environmentObject(undoManager)) {
                        HStack(spacing: 15) {
                            Text("⭐️")
                                .font(.title)
                            VStack(alignment: .leading) {
                                Text("Starred")
                                    .font(.headline)
                                Text("\(starredNoteCount) notes")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                // --- CATEGORIES SECTION (NOW PASSES A PREDICATE) ---
                Section(header: Text("Categories")) {
                    ForEach(NoteCategory.allCases) { category in
                        NavigationLink(destination: NoteCategoryListView(
                            title: category.rawValue,
                            predicate: NSPredicate(format: "category == %@", category.rawValue)
                        ).environmentObject(undoManager)) {
                            HStack(spacing: 15) {
                                Text(category.emoji)
                                    .font(.title)
                                
                                VStack(alignment: .leading) {
                                    Text(category.rawValue)
                                        .font(.headline)
                                    Text("\(noteCount(for: category)) notes")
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
