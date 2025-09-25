import SwiftUI

// The rawValue is now Int16, matching the Core Data model exactly.
enum TaskPriority: Int16, CaseIterable, Identifiable {
    case high = 0
    case medium = 1
    case low = 2

    // The id must now also be Int16
    var id: Int16 { self.rawValue }

    var displayName: String {
        switch self {
        case .high: return "High"
        case .medium: return "Medium"
        case .low: return "Low"
        }
    }
    
    var color: Color {
        switch self {
        case .high: return .red
        case .medium: return .orange
        case .low: return .blue
        }
    }
}
