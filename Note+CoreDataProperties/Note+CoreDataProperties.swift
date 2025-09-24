import Foundation
import CoreData

extension Note {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Note> {
        return NSFetchRequest<Note>(entityName: "Note")
    }

    @NSManaged public var title: String?
    @NSManaged public var content: String?
    @NSManaged public var timestamp: Date?
    // This new line makes the 'category' available in your code
    @NSManaged public var category: String?
}

extension Note: Identifiable { }
