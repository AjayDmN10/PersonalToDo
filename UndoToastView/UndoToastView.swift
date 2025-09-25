//
//  UndoToastView.swift
//  PersonalToDo
//
//  Created by Ajay  Subash on 25/09/25.
//


import SwiftUI

struct UndoToastView: View {
    @Binding var isShowing: Bool
    let undoAction: () -> Void
    
    @State private var timerWidth: CGFloat = 0
    
    var body: some View {
        VStack {
            Spacer() // Pushes the toast to the bottom
            
            HStack {
                Text("Item Deleted")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    undoAction()
                    isShowing = false
                }) {
                    Text("Undo")
                        .bold()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .background(
                ZStack(alignment: .leading) {
                    // Background of the toast
                    Capsule().fill(.ultraThinMaterial)
                    
                    // Countdown timer bar
                    Capsule()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: timerWidth)
                }
            )
            .clipShape(Capsule())
            .shadow(radius: 10)
            .padding()
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .onAppear {
                // Animate the timer bar over 5 seconds
                withAnimation(.linear(duration: 5.0)) {
                    timerWidth = .infinity // This will fill the capsule
                }
            }
        }
    }
}
