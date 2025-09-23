import SwiftUI

struct SettingsView: View {
    @AppStorage("isLoggedIn") var isLoggedIn = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account")) {
                    Button(action: {
                        isLoggedIn = false // Add logout logic here
                    }) {
                        Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
