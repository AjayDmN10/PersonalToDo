import SwiftUI

struct HomeView: View {
    @Binding var showGreeting: Bool
    var animationNamespace: Namespace.ID
    
    var body: some View {
        VStack(spacing: 0) {
            // Main content switches manually
            ZStack {
                switch selectedTab {
                case .notes: NotesView()
                case .tasks: TasksView()
                case .finance: FinanceView()
                case .settings: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom tab bar (HStack with rounded rectangle highlight)
            HStack(spacing: 12) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    // tab item UI here...
                }
            }
            .padding(8)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }
}
