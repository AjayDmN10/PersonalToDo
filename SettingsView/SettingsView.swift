import SwiftUI

// Add this small helper struct to make the URL identifiable
struct ShareableURL: Identifiable {
    let id = UUID()
    let url: URL
}

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("isLoggedIn") var isLoggedIn = false

    // --- CHANGE 1: Use a single state variable for the sheet ---
    @State private var shareableURL: ShareableURL?

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // ... (The rest of your UI cards for Account and Data Management)
                // Account Section Card
                VStack(alignment: .leading) {
                    Text("Account")
                        .font(.headline)
                        .padding([.top, .leading, .trailing])

                    // Logout Button Row
                    Button(action: {
                        isLoggedIn = false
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

                // Data Management Card
                VStack(alignment: .leading) {
                    Text("Data Management")
                        .font(.headline)
                        .padding([.top, .leading, .trailing])

                    // Export Data Button
                    Button(action: {
                        exportData()
                    }) {
                        HStack {
                            Label("Export Data", systemImage: "arrow.triangle.2.circlepath")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.primary)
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

                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("Settings")
            .background(Color(.systemBackground).ignoresSafeArea())
            // --- CHANGE 2: Use the .sheet(item:) modifier ---
            .sheet(item: $shareableURL) { item in
                ShareSheet(activityItems: [item.url])
            }
        }
    }

    // --- CHANGE 3: Update the export function ---
    private func exportData() {
        let exporter = DataExporter()
        if let url = exporter.exportData(context: viewContext) {
            self.shareableURL = ShareableURL(url: url)
        }
    }
}
