import Foundation

enum NoteCategory: String, CaseIterable, Identifiable {
    case study = "Study"
    case plans = "Plans"
    case work = "Work"
    case development = "Development"
    case other = "Other"

    var id: String { self.rawValue }

    var emoji: String {
        switch self {
        case .study: return "📚"
        case .plans: return "📅"
        case .work: return "💼"
        case .development: return "💻"
        case .other: return "📄"
        }
    }
}
