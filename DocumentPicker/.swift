//
//  SuccessPopupView.swift
//  PersonalToDo
//
//  Created by Ajay  Subash on 27/09/25.
//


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
        .shadow(radius: 10)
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