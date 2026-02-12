//
//  coreapi_test1App.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//

import SwiftUI

@main
struct coreapi_test1App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
