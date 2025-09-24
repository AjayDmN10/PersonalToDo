
import SwiftUI

struct EmptyStateView: View {
    let systemImageName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImageName)
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.6))
            
            Text(title)
                .font(.title2.bold())
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

struct EmptyStateView_Previews: PreviewProvider {
    static var previews: some View {
        EmptyStateView(systemImageName: "note.text.badge.plus", title: "No Notes Yet", message: "Tap the + button to create your first note and start capturing your ideas.")
    }
}
