import SwiftUI

struct ContentView: View {
    @AppStorage("username") private var storedUsername = ""
    
    @State private var selectedTab: Tab = .home
    @StateObject private var undoManager = UndoManager()
    
    enum Tab: String, CaseIterable {
        case home = "house.fill"
        case notes = "note.text"
        case tasks = "checkmark.circle.fill"
        case finance = "dollarsign.circle.fill"
        case settings = "gearshape.fill"
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main Content Area
            Group {
                switch selectedTab {
                case .home:
                    HomeView(selectedTab: $selectedTab)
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

            // --- NEW TRANSITIONING BOTTOM BAR ---
            // This container will seamlessly switch between the tab bar and the undo toast
            ZStack {
                if undoManager.isShowingToast {
                    UndoToastView(isShowing: $undoManager.isShowingToast) {
                        undoManager.undo()
                    }
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity))
                    )
                } else {
                    CustomTabBar(selectedTab: $selectedTab)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .move(edge: .bottom).combined(with: .opacity))
                        )
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            .animation(.easeInOut(duration: 0.3), value: undoManager.isShowingToast)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .environmentObject(undoManager)
    }
}


// The CustomTabBar view remains exactly the same as the one you provided
struct CustomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Namespace private var animationNamespace

    var body: some View {
        HStack {
            ForEach(ContentView.Tab.allCases, id: \.self) { tab in
                Button(action: {
                    HapticManager.instance.impact(style: .light)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 2) {
                        Image(systemName: tab.rawValue)
                            .font(.title2)
                            .frame(maxWidth: .infinity)
                        
                        if selectedTab == tab {
                            Circle()
                                .frame(width: 6, height: 6)
                                .matchedGeometryEffect(id: "indicator", in: animationNamespace)
                        }
                    }
                    .foregroundColor(selectedTab == tab ? .blue : .gray)
                }
            }
        }
        .padding()
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
        )
    }
}
