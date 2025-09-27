import SwiftUI
import CoreData

struct NoteCategoryListView: View {
    // This view now has its own FetchRequest, which is the key to real-time updates.
    @FetchRequest private var notes: FetchedResults<Note>
    
    let title: String
    
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager
    
    // State for presenting sheets
    @State private var selectedNote: Note?
    @State private var showingEditor = false
    @State private var itemToShare: ShareableNote?

    // Custom initializer to set up the dynamic fetch request based on the predicate
    init(title: String, predicate: NSPredicate) {
        self.title = title
        _notes = FetchRequest(
            entity: Note.entity(),
            sortDescriptors: [
                NSSortDescriptor(keyPath: \Note.isStarred, ascending: false),
                NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)
            ],
            predicate: predicate,
            animation: .default
        )
    }

    var body: some View {
        if notes.isEmpty {
            EmptyStateView(
                systemImageName: "doc.text.magnifyingglass",
                title: "No Notes in \(title)",
                message: "Tap the + in the main notes screen to add one!"
            )
            .navigationTitle(title)
        } else {
            List {
                ForEach(notes) { note in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            if note.isStarred {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.headline)
                            }
                            Text(note.title ?? "Untitled")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        Text(note.content ?? "")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 5)
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            toggleStar(for: note)
                        } label: {
                            Label(note.isStarred ? "Unstar" : "Star", systemImage: note.isStarred ? "star.slash.fill" : "star.fill")
                        }
                        .tint(note.isStarred ? .gray : .yellow)
                    }
                    .contextMenu {
                        // Context menu buttons remain the same
                        Button { toggleStar(for: note) } label: { Label(note.isStarred ? "Unstar" : "Star", systemImage: "star.fill") }
                        Button { selectedNote = note; showingEditor = true } label: { Label("Edit", systemImage: "pencil") }
                        Button { shareNote(note) } label: { Label("Share", systemImage: "square.and.arrow.up") }
                        Divider()
                        Button(role: .destructive) { deleteNote(note) } label: { Label("Delete", systemImage: "trash") }
                    }
                }
                .onDelete(perform: deleteNotesWithSwipe)
            }
            .listStyle(.insetGrouped)
            .navigationTitle(title)
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: $selectedNote)
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(item: $itemToShare) { shareable in
                ShareSheet(activityItems: [shareable.text])
            }
        }
    }
    
    // --- HELPER FUNCTIONS ---
    
    private func toggleStar(for note: Note) {
        note.isStarred.toggle()
        saveContext()
    }
    
    private func shareNote(_ note: Note) {
        let title = note.title ?? "Untitled Note"
        let content = note.content ?? ""
        let shareText = "\(title)\n\n\(content)"
        self.itemToShare = ShareableNote(text: shareText)
    }
    
    private func deleteNote(_ note: Note) {
        withAnimation {
            undoManager.itemDeleted(note)
        }
    }
    
    private func deleteNotesWithSwipe(offsets: IndexSet) {
        withAnimation {
            offsets.map { notes[$0] }.forEach { note in
                undoManager.itemDeleted(note)
            }
        }
    }
    
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
}

// ShareableNote struct needs to be in this file if not declared globally
struct ShareableNote: Identifiable {
    let id = UUID()
    let text: String
}
