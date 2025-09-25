import SwiftUI
import CoreData

@main
struct PersonalToDoApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") var isLoggedIn = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    // Access the scenePhase environment variable to detect when the app becomes active
    @Environment(\.scenePhase) var scenePhase
    
    init() {
        // Request notification permission as soon as the app initializes
        NotificationManager.instance.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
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
        // Add a modifier to watch for scene changes
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                // When the user opens the app, clear the notification badge
                NotificationManager.instance.clearBadge()
            }
        }
    }
}
