import SwiftUI

// This helper struct is for the share sheet feature
struct ShareableURL: Identifiable {
    let id = UUID()
    let url: URL
}

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("isLoggedIn") var isLoggedIn = false

    // State for the share sheet
    @State private var shareableURL: ShareableURL?

    // State to control the document picker
    @State private var showingDocumentPicker = false
    
    // State for the success pop-up
    @State private var showSuccessPopup = false

    // Connect to the same AppStorage variable to control the theme
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        NavigationView {
            ZStack { // ZStack allows the popup to overlay the content
                VStack(spacing: 20) {
                    // Account Section Card
                    VStack(alignment: .leading) {
                        Text("Account")
                            .font(.headline)
                            .padding([.top, .leading, .trailing])
                        Button(action: { isLoggedIn = false }) {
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
                    
                    // Appearance Card
                    VStack(alignment: .leading) {
                        Text("Appearance")
                            .font(.headline)
                            .padding([.top, .leading, .trailing])

                        Toggle(isOn: $isDarkMode.animation(.easeInOut(duration: 0.5))) {
                            Label("Dark Appearance", systemImage: "moon.fill")
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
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
                        
                        // Export Data Button (with updated icon)
                        Button(action: { exportData() }) {
                            HStack {
                                Label("Export Data", systemImage: "arrow.up.doc")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)

                        // Import Data Button (newly added)
                        Button(action: { showingDocumentPicker = true }) {
                            HStack {
                                Label("Import Data", systemImage: "arrow.down.doc")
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
                .sheet(item: $shareableURL) { item in
                    ShareSheet(activityItems: [item.url])
                }
                .sheet(isPresented: $showingDocumentPicker) {
                    DocumentPicker { url in
                        let importer = DataImporter()
                        if importer.importData(from: url, context: viewContext) {
                            withAnimation {
                                showSuccessPopup = true
                            }
                        }
                    }
                }
                
                // --- SUCCESS POP-UP ---
                if showSuccessPopup {
                    SuccessPopupView(isShowing: $showSuccessPopup)
                }
            }
        }
    }

    private func exportData() {
        let exporter = DataExporter()
        if let url = exporter.exportData(context: viewContext) {
            self.shareableURL = ShareableURL(url: url)
        }
    }
}
