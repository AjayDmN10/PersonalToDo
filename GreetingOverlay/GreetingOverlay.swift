import SwiftUI

struct GreetingOverlay: View {
    @Binding var showGreeting: Bool
    var animationNamespace: Namespace.ID
    
    @State private var moveToHeader = false
    
    var body: some View {
        VStack {
            if moveToHeader {
                Spacer()
                HStack {
                    Text("👋 Hello!")
                        .font(.headline)
                        .matchedGeometryEffect(id: "greeting", in: animationNamespace)
                    Spacer()
                }
                .padding()
            } else {
                Spacer()
                Text("👋 Hello!")
                    .font(.largeTitle.bold())
                    .matchedGeometryEffect(id: "greeting", in: animationNamespace)
                Spacer()
            }
        }
        .background(Color(.systemBackground).opacity(0.95))
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    moveToHeader = true
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    showGreeting = false
                }
            }
        }
    }
}
