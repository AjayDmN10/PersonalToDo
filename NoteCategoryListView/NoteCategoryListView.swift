import SwiftUI
import CoreData // This was the missing import

struct NoteCategoryListView: View {
    let category: NoteCategory
    let notes: [Note]
    
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var undoManager: UndoManager
    @State private var selectedNote: Note?
    @State private var showingEditor = false

    var body: some View {
        if notes.isEmpty {
            EmptyStateView(
                systemImageName: "doc.text.magnifyingglass",
                title: "No Notes in \(category.rawValue)",
                message: "Tap the + in the main notes screen to add one!"
            )
            .navigationTitle(category.rawValue)
        } else {
            List {
                ForEach(notes) { note in
                    Button(action: {
                        selectedNote = note
                        showingEditor = true
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(note.title ?? "Untitled")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text(note.content ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 5)
                    }
                }
                .onDelete(perform: deleteNotes)
            }
            .listStyle(.insetGrouped)
            .navigationTitle(category.rawValue)
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(note: $selectedNote)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private func deleteNotes(offsets: IndexSet) {
            withAnimation {
                offsets.map { notes[$0] }.forEach { note in
                    // --- USE ENVIRONMENT OBJECT UNDO MANAGER ---
                    // Call the method on the custom UndoManager environment object.
                    undoManager.itemDeleted(note)
                }
            }
        }
}
