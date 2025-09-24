import SwiftUI
import CoreData

struct NoteEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @Binding var note: Note?

    @State private var title: String = ""
    @State private var content: String = ""

    var body: some View {
        NavigationView {
            Form {
                TextField("Title", text: $title)
                TextEditor(text: $content)
                    .frame(minHeight: 200)
            }
            .navigationTitle(note == nil ? "New Note" : "Edit Note")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveNote() }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear {
            if let n = note {
                title = n.title ?? ""
                content = n.content ?? ""
            }
        }
    }

    private func saveNote() {
        let n = note ?? Note(context: viewContext)
        n.title = title
        n.content = content
        n.timestamp = n.timestamp ?? Date()
        do {
            try viewContext.save()
            HapticManager.instance.notification(type: .success) // Haptic feedback for save
            dismiss()
        } catch {
            viewContext.rollback()
            print("Save error:", error)
        }
    }
}
