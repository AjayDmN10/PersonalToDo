import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    // State to hold the search text
    @State private var searchText = ""

    @State private var showingEditor = false
    @State private var selectedNote: Note? = nil

    var body: some View {
        NavigationView {
            // We use a separate view for the list to handle the dynamic search query
            NotesListView(searchText: searchText, selectedNote: $selectedNote, showingEditor: $showingEditor)
                .navigationTitle("Notes")
                .searchable(text: $searchText, prompt: "Search Notes") // Adds the search bar
                .toolbar {
                    Button(action: {
                        selectedNote = nil
                        showingEditor = true
                    }) {
                        Label("Add", systemImage: "plus")
                    }
                }
                .sheet(isPresented: $showingEditor) {
                    NoteEditorView(note: $selectedNote)
                        .environment(\.managedObjectContext, viewContext)
                }
        }
    }
}

// A new sub-view to contain the FetchRequest, which allows it to be dynamic
struct NotesListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest var notes: FetchedResults<Note>

    @Binding var selectedNote: Note?
    @Binding var showingEditor: Bool

    init(searchText: String, selectedNote: Binding<Note?>, showingEditor: Binding<Bool>) {
        _selectedNote = selectedNote
        _showingEditor = showingEditor
        
        // This is the core logic: create a fetch request that filters based on search text
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
        
        if !searchText.isEmpty {
            // Filters by title OR content containing the search text (case-insensitive)
            request.predicate = NSPredicate(format: "title CONTAINS[c] %@ OR content CONTAINS[c] %@", searchText, searchText)
        }
        
        _notes = FetchRequest(fetchRequest: request)
    }

    var body: some View {
        List {
            ForEach(notes) { note in
                Button(action: {
                    selectedNote = note
                    showingEditor = true
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(note.title ?? (note.content?.components(separatedBy: .newlines).first ?? "Untitled"))
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text(note.content ?? "")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
            .onDelete(perform: deleteNotes)
        }
        .listStyle(.plain)
    }
    
    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            HapticManager.instance.impact(style: .light) // Haptic feedback for delete
            offsets.map { notes[$0] }.forEach(viewContext.delete)
            try? viewContext.save()
        }
    }
}
