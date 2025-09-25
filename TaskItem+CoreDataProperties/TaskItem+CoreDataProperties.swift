import Foundation
import CoreData

extension TaskItem {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskItem> {
        return NSFetchRequest<TaskItem>(entityName: "TaskItem")
    }

    @NSManaged public var dueDate: Date?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var title: String?
    @NSManaged public var priority: Int16
    @NSManaged public var id: UUID?

}

extension TaskItem : Identifiable {

}
