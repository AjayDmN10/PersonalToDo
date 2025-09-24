import Foundation
import SwiftUI

enum TaskPriority: Int16, CaseIterable, Identifiable {
    case low = 0
    case medium = 1
    case high = 2

    var id: Self { self }

    var title: String {
        switch self {
        case .low:
            return "Low"
        case .medium:
            return "Medium"
        case .high:
            return "High"
        }
    }

    var color: Color {
        switch self {
        case .low:
            return .gray
        case .medium:
            return .orange
        case .high:
            return .red
        }
    }
    
    // The view for the priority indicator
    @ViewBuilder
    var indicator: some View {
        Rectangle()
            .fill(color)
            .frame(width: 5, height: 30)
            .cornerRadius(2.5)
    }
}
