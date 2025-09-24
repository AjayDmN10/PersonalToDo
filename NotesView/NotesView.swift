import SwiftUI
import CoreData

struct NotesView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @State private var searchText = ""

    @FetchRequest(
        entity: Note.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.timestamp, ascending: false)]
    ) private var notes: FetchedResults<Note>
    
    var query: Binding<String> {
        Binding {
            searchText
        } set: { newValue in
            searchText = newValue
            notes.nsPredicate = newValue.isEmpty
                ? nil
                : NSPredicate(format: "title CONTAINS[cd] %@ OR content CONTAINS[cd] %@", newValue, newValue)
        }
    }

    @State private var showingEditor = false
    @State private var selectedNote: Note? = nil

    var body: some View {
        NavigationView {
            VStack {
                if notes.isEmpty && searchText.isEmpty {
                    // --- NEW EMPTY STATE VIEW ---
                    EmptyStateView(
                        systemImageName: "note.text.badge.plus",
                        title: "No Notes Yet",
                        message: "Tap the + button to create your first note and start capturing your ideas."
                    )
                } else {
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
            }
            .searchable(text: query, prompt: "Search Notes")
            .navigationTitle("Notes")
            .toolbar {
                Button(action: {
                    HapticManager.instance.impact(style: .medium)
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
            HapticManager.instance.impact(style: .light)
            offsets.map { notes[$0] }.forEach(viewContext.delete)
            try? viewContext.save()
        }
    }
}
