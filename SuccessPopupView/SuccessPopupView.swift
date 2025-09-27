import SwiftUI

struct SuccessPopupView: View {
    @Binding var isShowing: Bool

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.green)
            Text("Import Successful!")
                .font(.headline)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.2), radius: 10)
        .transition(.scale.combined(with: .opacity))
        .onAppear {
            // Automatically hide the pop-up after 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation {
                    isShowing = false
                }
            }
        }
    }
}
