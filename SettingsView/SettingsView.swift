import SwiftUI

struct SettingsView: View {
    @AppStorage("isLoggedIn") var isLoggedIn = false

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Account Section Card
                VStack(alignment: .leading) {
                    Text("Account")
                        .font(.headline)
                        .padding([.top, .leading, .trailing])

                    // Logout Button Row
                    Button(action: {
                        isLoggedIn = false // Add logout logic here
                    }) {
                        HStack {
                            Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.red)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    .padding([.leading, .trailing, .bottom])
                }
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                .padding(.horizontal)

                Spacer() // Pushes the card to the top
            }
            .padding(.top, 20) // Add some space from the navigation title
            .navigationTitle("Settings")
            .background(Color(.systemBackground).ignoresSafeArea()) // Set a consistent background color
        }
    }
}
