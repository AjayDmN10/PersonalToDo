import SwiftUI

struct UndoToastView: View {
    @Binding var isShowing: Bool
    let undoAction: () -> Void
    
    @State private var timerWidth: CGFloat = 0
    @State private var capsuleWidth: CGFloat = 0 // To measure the view's width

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
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // This is the main background of the toast
                    Capsule().fill(.ultraThinMaterial)
                    
                    // This is the countdown timer bar inside
                    Capsule()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: timerWidth)
                }
                .onAppear {
                    // Get the actual width of the view to animate the timer correctly
                    self.capsuleWidth = geo.size.width
                    // Animate the timer bar over 5 seconds
                    withAnimation(.linear(duration: 5.0)) {
                        timerWidth = self.capsuleWidth
                    }
                }
            }
        )
        // Use the exact same shadow as the tab bar
        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
    }
}
