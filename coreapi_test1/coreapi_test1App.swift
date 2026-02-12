//
//  coreapi_test1App.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//
import SwiftUI

@main
struct coreapi_test1App: App {
    let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                // This makes Core Data available in all sub-pages
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}
