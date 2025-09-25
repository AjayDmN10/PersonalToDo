import SwiftUI

struct ContentView: View {
    @AppStorage("username") private var storedUsername = ""
    
    // The selectedTab is the source of truth for the entire view
    @State private var selectedTab: Tab = .home
    
    // Create an instance of our UndoManager
    @StateObject private var undoManager = UndoManager()
    
    // Enum for tabs with the filled icons you prefer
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

            // Your preferred Custom Floating Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
                .padding(.horizontal)
                .padding(.bottom, 8)
            
            // --- UNDO TOAST OVERLAY ---
            if undoManager.isShowingToast {
                UndoToastView(isShowing: $undoManager.isShowingToast) {
                    undoManager.undo()
                }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // Make the UndoManager available to all child views
        .environmentObject(undoManager)
    }
}


// --- The Custom Tab Bar View from the file you provided ---
struct CustomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Namespace private var animationNamespace

    var body: some View {
        HStack {
            ForEach(ContentView.Tab.allCases, id: \.self) { tab in
                Button(action: {
                    HapticManager.instance.impact(style: .light)
                    // Animate the change
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 2) {
                        Image(systemName: tab.rawValue)
                            .font(.title2)
                            .frame(maxWidth: .infinity)
                        
                        // The animated dot indicator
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
