import SwiftUI
import CoreData

@main
struct PersonalToDoApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") var isLoggedIn = false
    
    // AppStorage to save the user's theme choice.
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    init() {
        NotificationCenter.default.addObserver(
            forName: UIScene.didDisconnectNotification,
            object: nil,
            queue: .main
        ) { _ in
            UserDefaults.standard.set(false, forKey: "isLoggedIn")
        }
    }

    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    // Apply the selected color scheme (NO animation modifier here)
                    .preferredColorScheme(isDarkMode ? .dark : .light)
            } else {
                LoginView()
                    // Also apply the theme to the LoginView (NO animation modifier here)
                    .preferredColorScheme(isDarkMode ? .dark : .light)
            }
        }
    }
}
