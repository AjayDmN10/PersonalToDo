import SwiftUI
import CoreData

@main
struct PersonalToDoApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") var isLoggedIn = false
    
    // AppStorage to save the user's theme choice.
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    init() {
        // This observer logs the user out if the app scene is disconnected.
        NotificationCenter.default.addObserver(
            forName: UIScene.didDisconnectNotification,
            object: nil,
            queue: .main
        ) { _ in
            UserDefaults.standard.set(false, forKey: "isLoggedIn")
        }
        
        // Request notification permission on app launch
        NotificationManager.instance.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            // Use a Group to apply modifiers to both views
            Group {
                if isLoggedIn {
                    ContentView()
                        .environment(\.managedObjectContext, persistenceController.container.viewContext)
                } else {
                    LoginView()
                }
            }
            // Apply the theme to whatever view is currently shown
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
