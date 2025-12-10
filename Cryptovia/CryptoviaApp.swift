//
//  CryptoviaApp.swift
//  Cryptovia
//
//  Created by Madi Sharipov on 10.12.2025.
//

import SwiftUI
import CoreData

@main
struct CryptoviaApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
