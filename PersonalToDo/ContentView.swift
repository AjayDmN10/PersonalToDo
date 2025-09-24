import SwiftUI

struct ContentView: View {
    @AppStorage("username") private var storedUsername = ""
    
    @State private var selectedTab: Tab = .notes
    @State private var bounceScale: CGFloat = 1.0
    @Namespace private var animationNamespace

    enum Tab: String, CaseIterable {
        case notes = "note.text"
        case tasks = "checkmark.circle"
        case finance = "dollarsign.circle"
        case settings = "gearshape"
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Main Content
            ZStack {
                switch selectedTab {
                case .notes:
                    NotesView()
                case .tasks:
                    TasksView()
                case .finance:
                    FinanceView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // MARK: Custom Floating Tab Bar (Icons Only)
            HStack(spacing: 40) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Image(systemName: tab.rawValue)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(selectedTab == tab ? .blue : .gray)
                        .scaleEffect(selectedTab == tab ? bounceScale : 1.0)
                        .frame(width: 44, height: 44)
                        .onTapGesture {
                            // --- HAPTIC FEEDBACK ADDED HERE ---
                            HapticManager.instance.impact(style: .light)
                            
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                selectedTab = tab
                                bounceScale = 1.3
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                    bounceScale = 1.0
                                }
                            }
                        }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(.ultraThinMaterial) // blur effect
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
            )
            .padding(.bottom, 12)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
