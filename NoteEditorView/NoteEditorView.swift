import SwiftUI
import CoreData

struct NoteEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @Binding var note: Note?

    // State for the form fields
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var category: NoteCategory = .other // New state for category

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    
                    // New Category Picker
                    Picker("Category", selection: $category) {
                        ForEach(NoteCategory.allCases) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                }
                
                Section(header: Text("Content")) {
                    TextEditor(text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(note == nil ? "New Note" : "Edit Note")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        HapticManager.instance.notification(type: .success)
                        saveNote()
                    }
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
                // Load the existing category, defaulting to .other if not found
                category = NoteCategory(rawValue: n.category ?? "Other") ?? .other
            }
        }
    }

    private func saveNote() {
        let n = note ?? Note(context: viewContext)
        n.title = title
        n.content = content
        n.timestamp = n.timestamp ?? Date()
        n.category = category.rawValue // Save the selected category
        do {
            try viewContext.save()
            dismiss()
        } catch {
            viewContext.rollback()
            print("Save error:", error)
        }
    }
}
