import SwiftUI

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("isLoggedIn") var isLoggedIn = false

    // State for the share sheet
    @State private var isShowingShareSheet = false
    @State private var csvURL: URL?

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

                Spacer() // Pushes the cards to the top
            }
            .padding(.top, 20)
            .navigationTitle("Settings")
            .background(Color(.systemBackground).ignoresSafeArea())
            .sheet(isPresented: $isShowingShareSheet) {
                if let url = csvURL {
                    ShareSheet(activityItems: [url])
                }
            }
        }
    }

    // Function to trigger the export
    private func exportData() {
        let exporter = DataExporter()
        if let url = exporter.exportData(context: viewContext) {
            self.csvURL = url
            self.isShowingShareSheet = true
        }
    }
}
