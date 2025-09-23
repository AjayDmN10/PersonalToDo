import SwiftUI
import CoreData

@main
struct PersonalToDoApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") var isLoggedIn = false
    
    
    init() {
        NotificationCenter.default.addObserver(
            forName: UIScene.didDisconnectNotification,
            object: nil,
            queue: .main
        ) { _ in
            // Write directly to UserDefaults instead of capturing self
            UserDefaults.standard.set(false, forKey: "isLoggedIn")
        }
    }

    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            } else {
                LoginView()
            }
        }
    }
}
