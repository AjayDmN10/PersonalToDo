import SwiftUI
import CoreData

// We create an AppDelegate to respond to UIKit app lifecycle events, specifically when the app is about to terminate.
class AppDelegate: NSObject, UIApplicationDelegate {
    func applicationWillTerminate(_ application: UIApplication) {
        // This function is called when the app is about to be terminated by the user (e.g., swiping up from the app switcher) or by the system.
        // We set the 'isLoggedIn' flag in UserDefaults (which is what @AppStorage uses) to false.
        // This ensures the user is logged out on the next launch.
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
        print("App is terminating, logging user out.")
    }
}

@main
struct PersonalToDoApp: App {
    // Use @UIApplicationDelegateAdaptor to connect our AppDelegate to the SwiftUI app lifecycle.
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    let persistenceController = PersistenceController.shared
    @AppStorage("isLoggedIn") var isLoggedIn = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    // Access the scenePhase environment variable to detect when the app becomes active
    @Environment(\.scenePhase) var scenePhase
    
    init() {
        // Request notification permission as soon as the app initializes
        NotificationManager.instance.requestAuthorization()
        
        // --- DEBUGGING CODE TO FIND CUSTOM FONT NAME ---
        // This will print all loaded font family names to the Xcode console.
        // Look for your custom font in the output to get the exact name to use.
        for family in UIFont.familyNames.sorted() {
            let names = UIFont.fontNames(forFamilyName: family)
            print("Family: \(family) Font names: \(names)")
        }
        // --- END DEBUGGING CODE ---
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
        // This modifier remains the same, handling badge clearing when the app becomes active.
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                // When the user opens the app, clear the notification badge
                NotificationManager.instance.clearBadge()
            }
        }
    }
}
