import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    // 👇 Add this block
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Add some mock Notes for preview/demo
        for i in 0..<5 {
            let newNote = Note(context: viewContext)
            newNote.timestamp = Date()
            newNote.content = "Sample Note \(i + 1)"
        }
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "PersonalToDo") // must match your .xcdatamodeld name
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
    }
}
