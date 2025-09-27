import SwiftUI
import CoreData

struct NoteCategoryListView: View {
    // This view is now more generic to show any list of notes
    let title: String
    let notes: [Note]
    
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager
    @State private var selectedNote: Note?
    @State private var showingEditor = false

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
                    Button(action: {
                        selectedNote = note
                        showingEditor = true
                    }) {
                        HStack {
                            // --- NEW: Show a star if the note is starred ---
                            if note.isStarred {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                Text(note.title ?? "Untitled")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text(note.content ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .padding(.vertical, 5)
                    }
                    // --- NEW: Add the swipe-to-star gesture ---
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            toggleStar(for: note)
                        } label: {
                            Label(note.isStarred ? "Unstar" : "Star", systemImage: note.isStarred ? "star.slash.fill" : "star.fill")
                        }
                        .tint(note.isStarred ? .gray : .yellow)
                    }
                }
                .onDelete(perform: deleteNotes)
            }
            .listStyle(.insetGrouped)
            .navigationTitle(title)
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: $selectedNote)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private func toggleStar(for note: Note) {
        note.isStarred.toggle()
        do {
            try viewContext.save()
        } catch {
            print("Failed to star note: \(error)")
        }
    }
    
    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            offsets.map { notes[$0] }.forEach { note in
                undoManager.itemDeleted(note)
            }
        }
    }
}
