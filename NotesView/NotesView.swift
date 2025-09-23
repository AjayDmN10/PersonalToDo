import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    ) private var notes: FetchedResults<Note>

    @State private var showingEditor = false
    @State private var selectedNote: Note? = nil

    var body: some View {
        NavigationView {
            List {
                ForEach(notes) { note in
                    Button(action: {
                        selectedNote = note
                        showingEditor = true
                    }) {
                        VStack(alignment: .leading) {
                            Text(note.title ?? (note.content?.components(separatedBy: .newlines).first ?? "Untitled"))
                                .font(.headline)
                            Text(note.content ?? "")
                                .font(.subheadline)
                                .lineLimit(2)
                        }
                    }
                }
                .onDelete(perform: deleteNotes)
            }
            .navigationTitle("Notes")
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

    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            offsets.map { notes[$0] }.forEach(viewContext.delete)
            try? viewContext.save()
        }
    }
}
