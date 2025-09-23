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
