import SwiftUI

struct UndoToastView: View {
    @Binding var isShowing: Bool
    let undoAction: () -> Void
    
    @State private var timerWidth: CGFloat = 0
    
    var body: some View {
        HStack {
            Text("Item Deleted")
                .font(.headline)
            
            Spacer()
            
            Button(action: {
                // Immediately stop the timer and perform the undo action
                self.timerWidth = 0 // Stop timer animation
                undoAction()
                isShowing = false
            }) {
                Text("Undo")
                    .bold()
                    .foregroundColor(.blue)
            }
        }
        .padding() // Match the padding inside the tab bar
        .background(
            ZStack(alignment: .leading) {
                Capsule().fill(.ultraThinMaterial)
                
                // Countdown timer bar, now inside the main background
                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: timerWidth)
            }
        )
        // Use the exact same shadow as the tab bar
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
        .onAppear {
            // Animate the timer bar over 5 seconds
            withAnimation(.linear(duration: 5.0)) {
                timerWidth = .infinity
            }
        }
    }
}
