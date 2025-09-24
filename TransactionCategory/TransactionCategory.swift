import SwiftUI

// This enum defines the different expense categories
enum TransactionCategory: String, CaseIterable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case car = "Car"
    case entertainment = "Entertainment"
    case other = "Other"

    var id: Self { self }

    // This provides the SF Symbol icon name for each category
    var systemImageName: String {
        switch self {
        case .food:
            return "fork.knife"
        case .transport:
            return "tram.fill"
        case .car:
            return "car.fill"
        case .entertainment:
            return "popcorn.fill"
        case .other:
            return "tag.fill"
        }
    }
}
