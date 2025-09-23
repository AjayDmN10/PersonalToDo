import SwiftUI

struct ContentsView: View {
    // Enum for tabs used by the switch and tab bar
    enum Tab: CaseIterable, Hashable {
        case notes
        case tasks
        case finance
        case settings

        var title: String {
            switch self {
            case .notes: return "Notes"
            case .tasks: return "Tasks"
            case .finance: return "Finance"
            case .settings: return "Settings"
            }
        }

        var systemImage: String {
            switch self {
            case .notes: return "note.text"
            case .tasks: return "checkmark.circle"
            case .finance: return "dollarsign.circle"
            case .settings: return "gearshape"
            }
        }
    }

    // Selected tab state fixes the compile error
    @State private var selectedTab: Tab = .notes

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
                    Button(action: { selectedTab = tab }) {
                        HStack(spacing: 6) {
                            Image(systemName: tab.systemImage)
                            Text(tab.title)
                                .font(.subheadline)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            Group {
                                if selectedTab == tab {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.accentColor.opacity(0.15))
                                } else {
                                    Color.clear
                                }
                            }
                        )
                        .foregroundStyle(selectedTab == tab ? Color.accentColor : Color.primary)
                    }
                    .buttonStyle(.plain)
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

// Simple previews if needed
#Preview {
    ContentView()
}
