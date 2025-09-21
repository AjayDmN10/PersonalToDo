//
//  PersonalToDoApp.swift
//  PersonalToDo
//
//  Created by Ajay  Subash on 21/09/25.
//

import SwiftUI
import CoreData

@main
struct PersonalToDoApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
